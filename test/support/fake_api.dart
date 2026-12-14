import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wordmate/api/auth_session.dart';
import 'package:wordmate/app/app_services.dart';
import 'package:wordmate/config/app_config.dart';

const testConfig = AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'https://api.test', appVersion: '1.0.0');
const testTokens = AuthTokens(accessToken: 'at', refreshToken: 'rt');

http.Response jsonResponse(Object? body, [int status = 200]) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

http.Response errorResponse(int status, String code, {Map<String, Object?>? detail}) =>
    jsonResponse({'code': code, 'message': code, 'detail': detail, 'traceId': 't'}, status);

/// `GET /app/status` 응답. 기본은 점검·업데이트 없음.
Map<String, Object?> appStatusJson({
  bool maintenance = false,
  String? message,
  String? endsAt,
  String update = 'NONE',
  String? storeUrl,
}) =>
    {
      'maintenance': {'active': maintenance, 'message': message, 'endsAt': endsAt},
      'update': {'status': update, 'minVersion': null, 'latestVersion': null, 'storeUrl': storeUrl},
      'serverTime': '2026-12-14T00:00:00.000Z',
    };

typedef FakeHandler = FutureOr<http.Response> Function(http.Request request);

/// 가짜 서버. `'GET /users/me'`처럼 메서드와 경로로 답을 정한다. 없는 경로는 404.
class FakeApi {
  FakeApi([Map<String, FakeHandler>? routes]) : routes = {...?routes};

  final Map<String, FakeHandler> routes;
  final requests = <http.Request>[];

  /// 받은 요청의 `메서드 경로` 목록.
  List<String> get calls => [for (final r in requests) '${r.method} ${r.url.path}'];

  MockClient get client => MockClient((request) async {
        requests.add(request);
        final handler = routes['${request.method} ${request.url.path}'];
        return handler == null ? errorResponse(404, 'NOT_FOUND') : handler(request);
      });

  /// 이 서버에 붙은 [AppServices]. [tokens]가 있으면 로그인된 상태로 시작한다.
  AppServices services({AuthTokens? tokens}) =>
      AppServices.create(testConfig, store: MemoryTokenStore(tokens), httpClient: client);
}
