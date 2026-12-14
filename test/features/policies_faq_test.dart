import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:wordmate/app/api_loader.dart';
import 'package:wordmate/app/app.dart';
import 'package:wordmate/app/app_services.dart';
import 'package:wordmate/app/routes.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/features/auth/terms_models.dart';
import 'package:wordmate/features/support/support_models.dart';

import '../support/fake_api.dart';

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Map<String, Object?> _policy(String type, String title) => {
      'type': type,
      'version': '1.0',
      'title': title,
      'effectiveAt': '2026-12-01T00:00:00.000Z',
      'content': '## 제1조 목적\n이 약관은 서비스 이용 조건을 정한다.',
      'history': [
        {'version': '1.0', 'effectiveAt': '2026-12-01T00:00:00.000Z'},
      ],
    };

Map<String, Object?> _faq(String q, String a) =>
    {'faqId': q, 'category': 'ACCOUNT', 'question': q, 'answer': a, 'order': 0};

void main() {
  group('ApiLoader', () {
    Widget host(AppServices services, Future<String> Function() load) => AppServicesScope(
          services: services,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ApiLoader<String>(
              load: (_) => load(),
              builder: (context, state, reload) => GestureDetector(
                onTap: reload,
                child: Text(switch (state) {
                  ViewLoading() => 'loading',
                  ViewData(:final data) => 'data $data',
                  ViewFailure(:final message) => 'failure $message',
                }),
              ),
            ),
          ),
        );

    testWidgets('불러오는 중 → 데이터', (tester) async {
      final done = Completer<String>();
      await tester.pumpWidget(host(FakeApi().services(), () => done.future));
      expect(find.text('loading'), findsOneWidget);
      done.complete('ok');
      await _settle(tester);
      expect(find.text('data ok'), findsOneWidget);
    });

    testWidgets('실패하면 사용자용 문구, 다시 불러오면 성공', (tester) async {
      var fail = true;
      final api = FakeApi({'GET /x': (_) => fail ? throw http.ClientException('offline') : jsonResponse('ok')});
      final services = api.services();
      await tester.pumpWidget(host(services, () async => (await services.api.get('/x')) as String));
      await _settle(tester);
      expect(find.text('failure 인터넷 연결을 확인해 주세요.'), findsOneWidget);

      fail = false;
      await tester.tap(find.byType(Text));
      await _settle(tester);
      expect(find.text('data ok'), findsOneWidget);
    });
  });

  test('PolicyDocument·FaqEntry는 서버 응답을 읽는다', () {
    final doc = PolicyDocument.fromJson(_policy('TERMS', '서비스 이용약관'));
    expect(doc.title, '서비스 이용약관');
    expect(doc.content, startsWith('## 제1조'));

    final faq = FaqEntry.fromJson(_faq('비밀번호를 잊었어요', 'DataGSM에서 바꿔요.'));
    expect(faq.question, '비밀번호를 잊었어요');
    expect(faq.answer, 'DataGSM에서 바꿔요.');
  });

  testWidgets('약관 목록에서 고르면 그 약관을 로그인 없이 불러온다', (tester) async {
    final api = FakeApi({'GET /policies/PRIVACY': (_) => jsonResponse(_policy('PRIVACY', '개인정보 처리방침 전문'))});
    final services = api.services(tokens: testTokens);
    await services.session.restore();
    await tester.pumpWidget(WordMateApp(services: services, initialRoute: AppRoutes.policies));
    await _settle(tester);
    expect(find.text('서비스 이용약관'), findsOneWidget);

    await tester.tap(find.text('개인정보 처리방침'));
    await _settle(tester);
    expect(find.text('개인정보 처리방침 전문'), findsOneWidget);
    expect(find.text('제1조 목적'), findsOneWidget);
    expect(api.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  testWidgets('없는 약관이면 서버 문구와 다시 시도를 보여 준다', (tester) async {
    final api = FakeApi({'GET /policies/TERMS': (_) => errorResponse(404, 'POLICY_NOT_FOUND')});
    await tester.pumpWidget(WordMateApp(services: api.services(), initialRoute: AppRoutes.policies));
    await _settle(tester);
    await tester.tap(find.text('서비스 이용약관'));
    await _settle(tester);
    expect(find.text('POLICY_NOT_FOUND'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  testWidgets('FAQ는 서버 목록을 보여 주고, 비어 있으면 안내한다', (tester) async {
    final api = FakeApi({
      'GET /faqs': (_) => jsonResponse([_faq('대결은 어떻게 해요?', '대결 탭에서 시작해요.')]),
    });
    await tester.pumpWidget(WordMateApp(services: api.services(), initialRoute: AppRoutes.support));
    await _settle(tester);
    expect(find.text('대결은 어떻게 해요?'), findsOneWidget);

    api.routes['GET /faqs'] = (_) => jsonResponse([]);
    await tester.pumpWidget(WordMateApp(key: UniqueKey(), services: api.services(), initialRoute: AppRoutes.support));
    await _settle(tester);
    expect(find.text('등록된 질문이 없어요'), findsOneWidget);
  });
}
