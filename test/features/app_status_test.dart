import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/api/api_exception.dart';
import 'package:wordmate/api/auth_session.dart';
import 'package:wordmate/app/app.dart';
import 'package:wordmate/app/app_services.dart';
import 'package:wordmate/features/app_status/app_blocked_screen.dart';
import 'package:wordmate/features/app_status/app_status.dart';

import '../support/fake_api.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

FakeApi _server(Map<String, Object?> status) => FakeApi({
      'GET /app/status': (_) => jsonResponse(status),
      'GET /users/me': (_) => errorResponse(401, ApiErrorCode.authInvalid),
    });

void main() {
  group('AppStatus', () {
    test('점검 중이면 점검으로 막는다', () {
      final status = AppStatus.fromJson(
        appStatusJson(maintenance: true, message: '정기 점검', endsAt: '2026-12-14T09:00:00.000Z', update: 'REQUIRED'),
      );
      final block = status.block as MaintenanceBlock;
      expect(block.message, '정기 점검');
      expect(block.endsAt, DateTime.utc(2026, 12, 14, 9));
    });

    test('업데이트 필수면 업데이트로 막고, 권장이면 막지 않는다', () {
      final required = AppStatus.fromJson(appStatusJson(update: 'REQUIRED', storeUrl: 'market://x'));
      expect((required.block as UpdateRequiredBlock).storeUrl, 'market://x');

      final recommended = AppStatus.fromJson(appStatusJson(update: 'RECOMMENDED'));
      expect(recommended.block, isNull);
      expect(recommended.updateStatus, UpdateStatus.recommended);
    });

    test('모르는 업데이트 상태는 없음으로 본다', () {
      expect(AppStatus.fromJson(appStatusJson(update: 'SOMETHING_NEW')).updateStatus, UpdateStatus.none);
    });

    test('fetchAppStatus는 로그인 없이 플랫폼과 버전을 보낸다', () async {
      final api = _server(appStatusJson());
      final services = api.services(tokens: testTokens);
      await services.session.restore();
      await fetchAppStatus(services.api);
      final request = api.requests.single;
      expect(request.url.queryParameters, {'platform': 'ANDROID', 'version': '1.0.0'});
      expect(request.headers.containsKey('Authorization'), isFalse);
    });

    test('점검·업데이트 오류에서 막는 상태를 만든다', () {
      final maintenance = AppBlock.fromServerError(ServerException.fromResponse(
        503,
        '{"code":"MAINTENANCE","message":"점검","detail":{"message":"곧 끝나요","endsAt":"2026-12-14T09:00:00.000Z"}}',
      ));
      expect((maintenance as MaintenanceBlock).message, '곧 끝나요');
      expect(maintenance.endsAt, DateTime.utc(2026, 12, 14, 9));

      final update = AppBlock.fromServerError(ServerException.fromResponse(
        426,
        '{"code":"UPDATE_REQUIRED","message":"업데이트","detail":{"storeUrl":null}}',
      ));
      expect(update, isA<UpdateRequiredBlock>());
      expect(AppBlock.fromServerError(ServerException.fromResponse(500, '')), isNull);
    });
  });

  test('formatKstDateTime은 한국 시각으로 쓴다', () {
    expect(formatKstDateTime(DateTime.utc(2026, 12, 14, 9, 5)), '12월 14일 18:05');
  });

  group('AppServices', () {
    test('막힘은 다시 확인할 때까지 한 번만 알린다', () async {
      final services = FakeApi().services();
      final events = <AppBlock>[];
      services.blocks.listen(events.add);
      services.reportBlock(const MaintenanceBlock());
      services.reportBlock(const UpdateRequiredBlock());
      await Future<void>.delayed(Duration.zero);
      expect(events, hasLength(1));

      services.clearBlock();
      services.reportBlock(const UpdateRequiredBlock());
      await Future<void>.delayed(Duration.zero);
      expect(events, hasLength(2));
    });

    test('스토어 주소가 없으면 Play 스토어를 연다', () async {
      final opened = <Uri>[];
      final services = AppServices.create(testConfig, openUrl: (url) async {
        opened.add(url);
        return true;
      });
      await services.openStore(null);
      await services.openStore('market://details?id=x');
      expect(opened.map((u) => u.toString()), [AppServices.playStoreUrl, 'market://details?id=x']);
    });
  });

  group('WordMateApp', () {
    testWidgets('점검 중이면 시작할 때 점검 화면, 끝나면 다시 확인으로 이어간다', (tester) async {
      final api = _server(appStatusJson(maintenance: true, message: '정기 점검이에요', endsAt: '2026-12-14T09:00:00.000Z'));
      await tester.pumpWidget(WordMateApp(services: api.services()));
      await _settle(tester);
      expect(find.text('서버 점검 중이에요'), findsOneWidget);
      expect(find.text('정기 점검이에요\n12월 14일 18:00에 끝날 예정이에요.'), findsOneWidget);

      api.routes['GET /app/status'] = (_) => jsonResponse(appStatusJson());
      await tester.tap(find.text('다시 확인'));
      await _settle(tester);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);
    });

    testWidgets('업데이트 필수면 업데이트 화면에서 스토어를 연다', (tester) async {
      final opened = <Uri>[];
      final api = _server(appStatusJson(update: 'REQUIRED', storeUrl: 'https://store.test/app'));
      final services = AppServices.create(testConfig, store: MemoryTokenStore(), httpClient: api.client, openUrl: (url) async {
        opened.add(url);
        return true;
      });
      await tester.pumpWidget(WordMateApp(services: services));
      await _settle(tester);
      expect(find.text('업데이트가 필요해요'), findsOneWidget);

      await tester.tap(find.text('업데이트'));
      await _settle(tester);
      expect(opened.single.toString(), 'https://store.test/app');
    });

    testWidgets('업데이트 권장이면 안내하고 나중에를 누르면 이어간다', (tester) async {
      final api = _server(appStatusJson(update: 'RECOMMENDED'));
      await tester.pumpWidget(WordMateApp(services: api.services()));
      await _settle(tester);
      expect(find.text('새 버전이 나왔어요'), findsOneWidget);

      await tester.tap(find.text('나중에'));
      await _settle(tester);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);
    });

    testWidgets('쓰는 중 점검 오류를 받으면 점검 화면으로 간다', (tester) async {
      final services = _server(appStatusJson()).services();
      await tester.pumpWidget(WordMateApp(services: services));
      await _settle(tester);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);

      services.reportServerError(ServerException.fromResponse(503, '{"code":"MAINTENANCE","message":"점검","detail":null}'));
      await _settle(tester);
      expect(find.text('서버 점검 중이에요'), findsOneWidget);
    });
  });
}
