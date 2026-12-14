import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wordmate/api/api_client.dart';
import 'package:wordmate/api/api_exception.dart';
import 'package:wordmate/api/auth_session.dart';
import 'package:wordmate/config/app_config.dart';

const _config = AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'https://api.test', appVersion: '1.0.0');
const _old = AuthTokens(accessToken: 'at-old', refreshToken: 'rt-old');
const _new = AuthTokens(accessToken: 'at-new', refreshToken: 'rt-new');

http.Response _json(Object? body, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response _error(int status, String code) =>
    _json({'code': code, 'message': code, 'detail': null, 'traceId': 't'}, status);

/// 가짜 서버. `/auth/refresh`는 [refresh]가, 나머지는 [resource]가 답한다.
class _Server {
  _Server({required this.resource, http.Response Function(http.Request)? refresh})
      : refresh = refresh ?? ((_) => _json({'accessToken': 'at-new', 'refreshToken': 'rt-new', 'expiresIn': 1800}, 200));

  final FutureOr<http.Response> Function(http.Request request) resource;
  final http.Response Function(http.Request request) refresh;
  final requests = <http.Request>[];

  int get refreshCount => requests.where((r) => r.url.path == '/auth/refresh').length;

  MockClient get client => MockClient((request) async {
        requests.add(request);
        return request.url.path == '/auth/refresh' ? refresh(request) : resource(request);
      });
}

Future<(ApiClient, AuthSession, MemoryTokenStore)> _setup(_Server server, {AuthTokens? tokens = _old}) async {
  final store = MemoryTokenStore(tokens);
  final session = AuthSession(store);
  await session.restore();
  return (ApiClient(config: _config, auth: session, httpClient: server.client), session, store);
}

void main() {
  group('AuthSession', () {
    test('restore·signIn·signOut이 저장소와 상태를 맞춘다', () async {
      final store = MemoryTokenStore(_old);
      final session = AuthSession(store);
      expect(session.isSignedIn, isFalse);
      expect(await session.restore(), isTrue);
      expect(session.tokens, _old);

      await session.signIn(_new);
      expect(store.tokens, _new);

      final reasons = <SignOutReason>[];
      session.signedOut.listen(reasons.add);
      await session.signOut(SignOutReason.userRequested);
      await session.signOut(SignOutReason.userRequested); // 이미 로그아웃이면 무시
      await Future<void>.delayed(Duration.zero);
      expect(session.isSignedIn, isFalse);
      expect(store.tokens, isNull);
      expect(reasons, [SignOutReason.userRequested]);
    });

    test('AuthTokens.toString은 토큰 값을 드러내지 않는다', () {
      expect(_old.toString(), isNot(contains('at-old')));
    });
  });

  group('ApiClient 인증', () {
    test('로그인 상태면 Authorization을 붙이고, authenticated: false면 붙이지 않는다', () async {
      final server = _Server(resource: (_) => _json({}, 200));
      final (api, _, _) = await _setup(server);

      await api.get('/home');
      await api.send('POST', '/auth/datagsm', authenticated: false);

      expect(server.requests[0].headers['Authorization'], 'Bearer at-old');
      expect(server.requests[1].headers.containsKey('Authorization'), isFalse);
    });

    test('로그아웃 상태면 Authorization 없이 보낸다', () async {
      final server = _Server(resource: (_) => _json({}, 200));
      final (api, _, _) = await _setup(server, tokens: null);
      await api.get('/policies');
      expect(server.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('AUTH_TOKEN_EXPIRED면 갱신하고 같은 Idempotency-Key로 다시 보낸다', () async {
      final server = _Server(
        resource: (r) => r.headers['Authorization'] == 'Bearer at-new'
            ? _json({'ok': true}, 200)
            : _error(401, ApiErrorCode.authTokenExpired),
      );
      final (api, session, store) = await _setup(server);

      final result = await api.post('/battles/rooms', body: {'a': 1}, idempotencyKey: 'k-1');

      expect(result, {'ok': true});
      expect(server.requests.map((r) => r.url.path), ['/battles/rooms', '/auth/refresh', '/battles/rooms']);
      final refresh = server.requests[1];
      expect(refresh.headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(refresh.body), {'refreshToken': 'rt-old'});
      expect(server.requests[2].headers['Idempotency-Key'], 'k-1');
      expect(server.requests[2].body, server.requests[0].body);
      expect(session.tokens, _new);
      expect(store.tokens, _new);
    });

    test('동시에 여러 요청이 만료돼도 갱신은 한 번만 한다', () async {
      final gate = Completer<void>();
      final server = _Server(resource: (r) async {
        if (r.headers['Authorization'] == 'Bearer at-new') return _json({'path': r.url.path}, 200);
        await gate.future; // 세 요청이 모두 만료 응답을 받기 전에 갱신이 끝나지 않도록
        return _error(401, ApiErrorCode.authTokenExpired);
      });
      final (api, _, _) = await _setup(server);

      final calls = [api.get('/a'), api.get('/b'), api.get('/c')];
      await Future<void>.delayed(Duration.zero);
      gate.complete();
      final results = await Future.wait(calls);

      expect(results, [
        {'path': '/a'},
        {'path': '/b'},
        {'path': '/c'},
      ]);
      expect(server.refreshCount, 1);
    });

    test('갱신이 끝난 뒤 늦게 만료 응답을 받은 요청은 새 토큰으로 다시 보낸다', () async {
      var slowCalls = 0;
      final slow = Completer<void>();
      final server = _Server(resource: (r) async {
        if (r.headers['Authorization'] == 'Bearer at-new') return _json({}, 200);
        if (r.url.path == '/slow' && slowCalls++ == 0) await slow.future;
        return _error(401, ApiErrorCode.authTokenExpired);
      });
      final (api, _, _) = await _setup(server);

      final slowCall = api.get('/slow');
      await api.get('/fast'); // 여기서 갱신이 끝난다
      slow.complete();
      await slowCall;

      expect(server.refreshCount, 1);
    });

    test('갱신이 AUTH_REFRESH_REUSED면 로그아웃하고 이유를 알린다', () async {
      final server = _Server(
        resource: (_) => _error(401, ApiErrorCode.authTokenExpired),
        refresh: (_) => _error(401, ApiErrorCode.authRefreshReused),
      );
      final (api, session, store) = await _setup(server);
      final reasons = <SignOutReason>[];
      session.signedOut.listen(reasons.add);

      await expectLater(
        api.get('/home'),
        throwsA(isA<ServerException>().having((e) => e.code, 'code', ApiErrorCode.authRefreshReused)),
      );
      await Future<void>.delayed(Duration.zero);
      expect(session.isSignedIn, isFalse);
      expect(store.tokens, isNull);
      expect(reasons, [SignOutReason.refreshReused]);
    });

    test('갱신이 AUTH_REFRESH_EXPIRED면 sessionExpired로 로그아웃', () async {
      final server = _Server(
        resource: (_) => _error(401, ApiErrorCode.authTokenExpired),
        refresh: (_) => _error(401, ApiErrorCode.authRefreshExpired),
      );
      final (api, session, _) = await _setup(server);
      final reasons = <SignOutReason>[];
      session.signedOut.listen(reasons.add);

      await expectLater(api.get('/home'), throwsA(isA<ServerException>()));
      await Future<void>.delayed(Duration.zero);
      expect(reasons, [SignOutReason.sessionExpired]);
    });

    test('갱신 중 네트워크 오류·5xx면 로그인 상태를 그대로 둔다', () async {
      final network = _Server(
        resource: (_) => _error(401, ApiErrorCode.authTokenExpired),
        refresh: (_) => throw http.ClientException('offline'),
      );
      final (api, session, _) = await _setup(network);
      await expectLater(api.get('/home'), throwsA(isA<NetworkException>()));
      expect(session.tokens, _old);

      final down = _Server(
        resource: (_) => _error(401, ApiErrorCode.authTokenExpired),
        refresh: (_) => _error(503, ApiErrorCode.serviceUnavailable),
      );
      final (api2, session2, _) = await _setup(down);
      await expectLater(api2.get('/home'), throwsA(isA<ServerException>()));
      expect(session2.tokens, _old);
    });

    test('AUTH_INVALID면 갱신하지 않고 로그아웃', () async {
      final server = _Server(resource: (_) => _error(401, ApiErrorCode.authInvalid));
      final (api, session, _) = await _setup(server);

      await expectLater(api.get('/home'), throwsA(isA<ServerException>()));
      expect(server.refreshCount, 0);
      expect(session.isSignedIn, isFalse);
    });

    test('401이 아닌 오류는 로그인 상태를 건드리지 않는다', () async {
      final server = _Server(resource: (_) => _error(403, ApiErrorCode.termsAgreementRequired));
      final (api, session, _) = await _setup(server);

      await expectLater(api.get('/home'), throwsA(isA<ServerException>()));
      expect(session.tokens, _old);
    });
  });
}
