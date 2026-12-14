import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wordmate/api/api_client.dart';
import 'package:wordmate/api/api_exception.dart';
import 'package:wordmate/config/app_config.dart';

const _config = AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'https://api.test', appVersion: '1.2.3');

ApiClient _client(MockClientHandler handler, {Duration timeout = const Duration(seconds: 15)}) =>
    ApiClient(config: _config, httpClient: MockClient(handler), timeout: timeout);

http.Response _json(Object? body, int status) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('필수 헤더를 붙이고 JSON 응답을 돌려준다', () async {
    late http.Request sent;
    final api = _client((request) async {
      sent = request;
      return _json({'name': '토익 단어'}, 200);
    });

    final result = await api.get('/packs/1', query: {'size': 20, 'cursor': null});

    expect(result, {'name': '토익 단어'});
    expect(sent.method, 'GET');
    expect(sent.url.toString(), 'https://api.test/packs/1?size=20');
    expect(sent.headers['X-Client-Platform'], 'ANDROID');
    expect(sent.headers['X-Client-Version'], '1.2.3');
    expect(sent.headers['Accept'], 'application/json');
    expect(sent.headers.containsKey('Idempotency-Key'), isFalse);
    expect(sent.body, isEmpty);
  });

  test('본문은 JSON으로, Idempotency-Key와 추가 헤더를 함께 보낸다', () async {
    late http.Request sent;
    final api = _client((request) async {
      sent = request;
      return http.Response('', 204);
    });

    final result = await api.send(
      'POST',
      '/battles/rooms',
      body: {'packId': 'p1', 'title': '한글'},
      idempotencyKey: 'key-1',
      headers: {'Authorization': 'Bearer t'},
    );

    expect(result, isNull);
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(jsonDecode(sent.body), {'packId': 'p1', 'title': '한글'});
    expect(sent.headers['Idempotency-Key'], 'key-1');
    expect(sent.headers['Authorization'], 'Bearer t');
  });

  test('2xx가 아니면 서버 오류 본문을 ServerException으로 바꾼다', () async {
    final api = _client((_) async => _json(
          {'code': 'ROOM_FULL', 'message': '방이 가득 찼어요.', 'detail': null, 'traceId': 't-1'},
          409,
        ));

    await expectLater(
      api.post('/battles/rooms/ABC123/join'),
      throwsA(isA<ServerException>()
          .having((e) => e.statusCode, 'statusCode', 409)
          .having((e) => e.code, 'code', 'ROOM_FULL')
          .having((e) => e.message, 'message', '방이 가득 찼어요.')
          .having((e) => e.traceId, 'traceId', 't-1')),
    );
  });

  test('연결 실패는 NetworkException', () async {
    final socket = _client((_) => throw const SocketException('no route'));
    await expectLater(socket.get('/home'), throwsA(isA<NetworkException>().having((e) => e.timedOut, 'timedOut', false)));

    final client = _client((_) => throw http.ClientException('closed'));
    await expectLater(client.get('/home'), throwsA(isA<NetworkException>()));
  });

  test('시간 안에 응답이 없으면 timedOut NetworkException', () async {
    final api = _client(
      (_) => Completer<http.Response>().future,
      timeout: const Duration(milliseconds: 10),
    );
    await expectLater(api.get('/home'), throwsA(isA<NetworkException>().having((e) => e.timedOut, 'timedOut', true)));
  });

  test('성공 응답이 JSON이 아니면 ResponseFormatException', () async {
    final api = _client((_) async => http.Response('<html></html>', 200));
    await expectLater(api.get('/home'), throwsA(isA<ResponseFormatException>()));
  });

  test('uri는 서버 주소의 경로 뒤에 붙이고 쿼리를 합친다', () {
    final api = ApiClient(
      config: const AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'https://api.test/v1', appVersion: '1'),
      httpClient: MockClient((_) async => http.Response('', 204)),
    );
    expect(api.uri('/words', {'q': '사과 apple', 'size': 10}).toString(), 'https://api.test/v1/words?q=%EC%82%AC%EA%B3%BC+apple&size=10');
  });

  test('newIdempotencyKey는 매번 다른 UUID v4', () {
    final keys = {for (var i = 0; i < 100; i++) ApiClient.newIdempotencyKey()};
    expect(keys, hasLength(100));
    final uuidV4 = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');
    expect(keys.every(uuidV4.hasMatch), isTrue);
  });
}
