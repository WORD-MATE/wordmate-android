import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wordmate/api/api_exception.dart';
import 'package:wordmate/api/auth_session.dart';
import 'package:wordmate/app/app.dart';
import 'package:wordmate/app/routes.dart';
import 'package:wordmate/features/auth/me.dart';
import 'package:wordmate/features/auth/start_destination.dart';

import '../support/fake_api.dart';

Map<String, Object?> _me({String role = 'STUDENT', bool isAdmin = false, List<String> classes = const []}) => {
      'userId': 'u1',
      'name': '홍길동',
      'studentNumber': null,
      'grade': null,
      'classNo': null,
      'number': null,
      'role': role,
      'isAdmin': isAdmin,
      'avatarId': 'default',
      'representativeBadgeId': null,
      'rankingPublic': true,
      'rankingOnboarded': false,
      'level': {'level': 1, 'tier': 'BRONZE', 'totalXp': 0, 'currentLevelXp': 0, 'nextLevelXp': 100},
      'teacherClasses': [
        for (final id in classes) {'classId': id, 'grade': 1, 'classNo': 1},
      ],
    };

FakeApi _server({Map<String, Object?>? me, bool needsAgreement = false}) => FakeApi({
      'GET /app/status': (_) => jsonResponse(appStatusJson()),
      'GET /users/me': (_) => jsonResponse(me ?? _me()),
      'GET /users/me/agreements': (_) => jsonResponse({'policies': [], 'needsAgreement': needsAgreement}),
    });

/// 화면 이동을 끝까지 그린다. 메인 탭은 로딩 표시가 계속 돌아 `pumpAndSettle`을 쓸 수 없다.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('resolveStartDestination', () {
    Future<StartDestination> resolve(FakeApi api, {AuthTokens? tokens = testTokens}) {
      final services = api.services(tokens: tokens);
      return resolveStartDestination(services.session, services.api);
    }

    test('토큰이 없으면 서버에 묻지 않고 로그인', () async {
      final api = _server();
      expect(await resolve(api, tokens: null), StartDestination.login);
      expect(api.requests, isEmpty);
    });

    test('약관 동의 전이면 약관 화면', () async {
      expect(await resolve(_server(needsAgreement: true)), StartDestination.terms);
    });

    test('학생은 학생 메인', () async {
      final api = _server();
      expect(await resolve(api), StartDestination.studentMain);
      expect(api.calls, unorderedEquals(['GET /users/me', 'GET /users/me/agreements']));
      expect(api.requests.first.headers['Authorization'], 'Bearer at');
    });

    test('교사는 담당 반이 없으면 반 선택, 있으면 교사 메인', () async {
      expect(await resolve(_server(me: _me(role: 'TEACHER'))), StartDestination.teacherClassSelect);
      expect(await resolve(_server(me: _me(role: 'TEACHER', classes: ['c1']))), StartDestination.teacherMain);
      expect(await resolve(_server(me: _me(role: 'TEACHER', isAdmin: true))), StartDestination.teacherMain);
    });

    test('토큰이 무효면 로그아웃되고 로그인', () async {
      final api = FakeApi({
        'GET /users/me': (_) => errorResponse(401, ApiErrorCode.authInvalid),
        'GET /users/me/agreements': (_) => errorResponse(401, ApiErrorCode.authInvalid),
      });
      final services = api.services(tokens: testTokens);
      expect(await resolveStartDestination(services.session, services.api), StartDestination.login);
      expect(services.session.isSignedIn, isFalse);
    });

    test('서버 오류는 로그인 상태를 지키고 그대로 던진다', () async {
      final api = FakeApi({
        'GET /users/me': (_) => errorResponse(500, ApiErrorCode.internalError),
        'GET /users/me/agreements': (_) => jsonResponse({'policies': [], 'needsAgreement': false}),
      });
      final services = api.services(tokens: testTokens);
      await expectLater(resolveStartDestination(services.session, services.api), throwsA(isA<ServerException>()));
      expect(services.session.isSignedIn, isTrue);
    });
  });

  test('Me.fromJson은 역할과 담당 반을 읽는다', () {
    final me = Me.fromJson(_me(role: 'TEACHER', classes: ['c1', 'c2']));
    expect(me.role, UserRole.teacher);
    expect(me.teacherClassIds, ['c1', 'c2']);
  });

  group('WordMateApp', () {
    testWidgets('로그인 안 했으면 시작 화면에서 로그인으로 간다', (tester) async {
      await tester.pumpWidget(WordMateApp(services: _server().services()));
      await _settle(tester);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);
    });

    testWidgets('로그인돼 있으면 학생 메인으로 간다', (tester) async {
      await tester.pumpWidget(WordMateApp(services: _server().services(tokens: testTokens)));
      await _settle(tester);
      expect(find.bySemanticsLabel('랭킹'), findsWidgets);
      expect(find.text('DataGSM으로 로그인'), findsNothing);
    });

    testWidgets('서버에 닿지 못하면 다시 시도할 수 있다', (tester) async {
      var fail = true;
      final api = _server();
      api.routes['GET /users/me'] = (_) => fail ? throw http.ClientException('offline') : jsonResponse(_me());
      await tester.pumpWidget(WordMateApp(services: api.services(tokens: testTokens)));
      await _settle(tester);
      expect(find.text('인터넷 연결을 확인해 주세요.'), findsOneWidget);

      fail = false;
      await tester.tap(find.text('다시 시도'));
      await _settle(tester);
      expect(find.text('인터넷 연결을 확인해 주세요.'), findsNothing);
      expect(find.bySemanticsLabel('랭킹'), findsWidgets);
    });

    testWidgets('강제 로그아웃되면 로그인 화면에서 이유를 보여 준다', (tester) async {
      final services = _server().services(tokens: testTokens);
      await tester.pumpWidget(WordMateApp(services: services));
      await _settle(tester);

      await services.session.signOut(SignOutReason.sessionExpired);
      await _settle(tester);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);
      expect(find.text('로그인이 만료됐어요. 다시 로그인해 주세요.'), findsOneWidget);
    });

    testWidgets('로그아웃은 서버에 알리고 토큰을 지운다', (tester) async {
      final api = _server();
      api.routes['POST /auth/logout'] = (_) => jsonResponse(null, 204);
      final services = api.services(tokens: testTokens);
      await services.session.restore();
      await tester.pumpWidget(WordMateApp(services: services, initialRoute: AppRoutes.myAccount));
      await _settle(tester);

      await tester.tap(find.text('로그아웃'));
      await _settle(tester);
      // 확인 시트의 로그아웃 버튼.
      await tester.tap(find.text('로그아웃').last);
      await _settle(tester);

      expect(api.calls, contains('POST /auth/logout'));
      expect(api.requests.last.body, '{"refreshToken":"rt"}');
      expect(services.session.isSignedIn, isFalse);
      expect(find.text('DataGSM으로 로그인'), findsOneWidget);
      expect(find.text('로그인이 만료됐어요. 다시 로그인해 주세요.'), findsNothing);
    });
  });
}
