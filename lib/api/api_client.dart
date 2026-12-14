import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:math';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';
import 'auth_session.dart';
import 'json_reader.dart';

/// 서버 API 클라이언트.
///
/// - 모든 요청에 `X-Client-Platform`·`X-Client-Version`을 붙인다.
/// - [auth]가 로그인 상태면 `Authorization: Bearer`를 붙인다. `AUTH_TOKEN_EXPIRED`면 토큰을 갱신한 뒤
///   같은 요청을 한 번 다시 보낸다. 다시 로그인해야 하면(갱신 실패·`AUTH_INVALID`) [AuthSession.signOut].
/// - 본문은 JSON으로 보내고, 응답은 디코딩한 JSON(`Map`·`List` 등)으로 돌려준다. 204면 null.
/// - 실패하면 [ApiException]을 던진다: 2xx가 아니면 [ServerException], 서버에 닿지 못하면
///   [NetworkException], 성공 응답이 JSON이 아니면 [ResponseFormatException].
///
/// ```dart
/// final page = CursorPage.fromJson(
///   await api.get('/packs', query: {'size': 20}),
///   WordPackSummary.fromJson,
/// );
/// await api.post('/battles/rooms', body: {...}, idempotencyKey: ApiClient.newIdempotencyKey());
/// ```
class ApiClient {
  ApiClient({
    required this.config,
    this.auth,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
    this.onServerError,
  }) : _http = httpClient ?? http.Client();

  final AppConfig config;

  /// 로그인 상태. 없으면 인증 헤더 없이 보낸다.
  final AuthSession? auth;

  final http.Client _http;

  /// 요청 하나가 끝날 때까지 기다리는 최대 시간.
  final Duration timeout;

  /// 서버가 오류로 답할 때마다 부른다. 점검(503 `MAINTENANCE`)·강제 업데이트(426 `UPDATE_REQUIRED`)처럼
  /// 어느 화면에서든 같은 처리를 해야 하는 오류를 앱이 한곳에서 받는다. 오류는 그대로 던져진다.
  final void Function(ServerException error)? onServerError;

  /// 서버가 받는 플랫폼 값.
  static const platform = 'ANDROID';

  Future<Object?> get(String path, {Map<String, Object?>? query}) => send('GET', path, query: query);

  Future<Object?> post(String path, {Object? body, Map<String, Object?>? query, String? idempotencyKey}) =>
      send('POST', path, body: body, query: query, idempotencyKey: idempotencyKey);

  Future<Object?> put(String path, {Object? body, String? idempotencyKey}) =>
      send('PUT', path, body: body, idempotencyKey: idempotencyKey);

  Future<Object?> patch(String path, {Object? body, String? idempotencyKey}) =>
      send('PATCH', path, body: body, idempotencyKey: idempotencyKey);

  Future<Object?> delete(String path, {Object? body, Map<String, Object?>? query}) =>
      send('DELETE', path, body: body, query: query);

  /// 요청을 보내고 응답 JSON을 돌려준다.
  ///
  /// [query]의 null 값은 빼고, 나머지는 `toString()`으로 보낸다.
  /// [idempotencyKey]를 주면 `Idempotency-Key`로 보낸다. 같은 요청을 다시 보낼 때는 같은 키를 쓴다.
  /// [authenticated]가 false면 로그인 상태여도 인증 헤더를 붙이지 않는다 (로그인 요청 등).
  Future<Object?> send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    String? idempotencyKey,
    bool authenticated = true,
  }) async {
    Future<Object?> attempt(AuthTokens? tokens) => _sendOnce(
          method,
          path,
          body: body,
          query: query,
          idempotencyKey: idempotencyKey,
          accessToken: tokens?.accessToken,
        );

    final session = authenticated ? auth : null;
    final tokens = session?.tokens;
    if (session == null || tokens == null) return attempt(null);

    try {
      return await attempt(tokens);
    } on ServerException catch (e) {
      if (e.statusCode != 401) rethrow;
      if (e.code != ApiErrorCode.authTokenExpired) {
        // 원격 로그아웃·탈퇴 등으로 토큰이 무효.
        await session.signOut(SignOutReason.sessionExpired);
        rethrow;
      }
    }

    // 액세스 토큰 만료: 갱신하고 같은 요청(같은 Idempotency-Key)을 한 번만 다시 보낸다.
    final fresh = await _refresh(session, tokens);
    try {
      return await attempt(fresh);
    } on ServerException catch (e) {
      if (e.statusCode == 401) await session.signOut(SignOutReason.sessionExpired);
      rethrow;
    }
  }

  /// 진행 중인 토큰 갱신. 여러 요청이 동시에 만료돼도 `/auth/refresh`는 한 번만 보낸다.
  ///
  /// 서버는 이미 쓴 리프레시 토큰이 10초 뒤에 다시 오면 기기를 로그아웃시키므로 한 번만 보내야 한다.
  Future<AuthTokens>? _refreshing;

  Future<AuthTokens> _refresh(AuthSession session, AuthTokens expired) {
    final current = session.tokens;
    // 이 요청이 응답을 기다리는 사이 다른 요청이 이미 갱신했으면 그 토큰을 쓴다.
    if (current != null && current != expired && _refreshing == null) return Future.value(current);
    return _refreshing ??= _requestRefresh(session, current ?? expired).whenComplete(() => _refreshing = null);
  }

  Future<AuthTokens> _requestRefresh(AuthSession session, AuthTokens current) async {
    try {
      final json = await _sendOnce('POST', '/auth/refresh', body: {'refreshToken': current.refreshToken});
      final map = JsonReader.map(json, 'TokenResponse');
      final tokens = AuthTokens(
        accessToken: JsonReader.string(map, 'accessToken'),
        refreshToken: JsonReader.string(map, 'refreshToken'),
      );
      await session.signIn(tokens);
      return tokens;
    } on ServerException catch (e) {
      // 401(만료·재사용)이면 다시 로그인해야 한다. 네트워크 오류·5xx는 로그인 상태를 그대로 둔다.
      if (e.statusCode == 401) {
        await session.signOut(
          e.code == ApiErrorCode.authRefreshReused ? SignOutReason.refreshReused : SignOutReason.sessionExpired,
        );
      }
      rethrow;
    }
  }

  Future<Object?> _sendOnce(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
    String? idempotencyKey,
    String? accessToken,
  }) async {
    final request = http.Request(method, uri(path, query));
    request.headers.addAll({
      'Accept': 'application/json',
      'X-Client-Platform': platform,
      'X-Client-Version': config.appVersion,
      'Idempotency-Key': ?idempotencyKey,
      if (accessToken != null) 'Authorization': 'Bearer $accessToken',
    });
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      // 연결·응답 본문 받기까지 모두 [timeout] 안에 끝나야 한다.
      response = await _http.send(request).then(http.Response.fromStream).timeout(timeout);
    } on TimeoutException catch (e) {
      throw NetworkException(timedOut: true, cause: e);
    } on SocketException catch (e) {
      throw NetworkException(cause: e);
    } on http.ClientException catch (e) {
      throw NetworkException(cause: e);
    }

    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final error = ServerException.fromResponse(response.statusCode, text);
      onServerError?.call(error);
      throw error;
    }
    if (response.statusCode == 204 || text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException catch (e) {
      throw ResponseFormatException('$method $path: JSON이 아님 (${e.message})');
    }
  }

  /// [path]를 서버 주소에 붙인다. [path]는 `/`로 시작한다.
  Uri uri(String path, [Map<String, Object?>? query]) {
    assert(path.startsWith('/'), 'path는 /로 시작해야 합니다: $path');
    final params = {
      for (final entry in (query ?? const {}).entries)
        if (entry.value != null) entry.key: entry.value.toString(),
    };
    final base = Uri.parse('${config.apiBaseUrl}$path');
    return params.isEmpty ? base : base.replace(queryParameters: {...base.queryParameters, ...params});
  }

  void close() => _http.close();

  static final _random = Random.secure();

  /// `Idempotency-Key`로 쓸 UUID v4.
  static String newIdempotencyKey() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // 버전 4
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // RFC 4122 변형
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
