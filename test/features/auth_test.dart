import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/auth/login_screen.dart';
import 'package:wordmate/features/auth/policy_detail_screen.dart';
import 'package:wordmate/features/auth/terms_agreement_screen.dart';
import 'package:wordmate/features/auth/terms_models.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _policies = TermsAgreementData(userName: '한국', policies: [
  PolicySummary(id: 'terms', title: '서비스 이용약관', required: true),
  PolicySummary(id: 'privacy', title: '개인정보 수집·이용 동의', required: true),
  PolicySummary(id: 'marketing', title: '마케팅 정보 수신', required: false),
]);

void main() {
  testWidgets('LoginScreen은 로그인 중이면 버튼을 막는다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(LoginScreen(onLogin: () => taps++)));
    await tester.tap(find.text('DataGSM으로 로그인'));
    expect(taps, 1);
    await tester.pumpWidget(_app(LoginScreen(onLogin: () => taps++, loggingIn: true)));
    await tester.tap(find.text('DataGSM으로 로그인'));
    expect(taps, 1);
  });

  testWidgets('TermsAgreementScreen은 필수 약관을 모두 골라야 시작할 수 있다', (tester) async {
    Set<String>? submitted;
    await tester.pumpWidget(_app(TermsAgreementScreen(
      state: const ViewState.data(_policies),
      onSubmit: (ids) => submitted = ids,
      onOpenPolicy: (_) {},
    )));
    expect(find.text('한국님, 환영해요!\n약관에 동의해 주세요'), findsOneWidget);

    await tester.tap(find.text('[필수] 서비스 이용약관'));
    await tester.pump();
    await tester.tap(find.text('동의하고 시작하기'));
    expect(submitted, isNull);

    await tester.tap(find.text('[필수] 개인정보 수집·이용 동의'));
    await tester.pump();
    await tester.tap(find.text('동의하고 시작하기'));
    expect(submitted, {'terms', 'privacy'});

    await tester.tap(find.text('전체 동의하기'));
    await tester.pump();
    await tester.tap(find.text('동의하고 시작하기'));
    expect(submitted, {'terms', 'privacy', 'marketing'});
  });

  testWidgets('TermsAgreementScreen은 불러오는 중에 버튼을 숨긴다', (tester) async {
    await tester.pumpWidget(_app(TermsAgreementScreen(state: const ViewState.loading(), onSubmit: (_) {}, onOpenPolicy: (_) {})));
    expect(find.text('동의하고 시작하기'), findsNothing);
  });

  testWidgets('PolicyDetailScreen은 마크다운 소제목으로 나눠 그린다', (tester) async {
    var agreed = 0;
    await tester.pumpWidget(_app(PolicyDetailScreen(
      state: const ViewState.data(PolicyDocument(
        title: '마케팅 정보 수신 동의',
        content: '## 수신 내용\n새 단어팩 출시\n\n## 철회\n마이 > 알림 설정에서 끌 수 있습니다.',
      )),
      onBack: () {},
      onAgree: () => agreed++,
    )));
    expect(find.text('수신 내용'), findsOneWidget);
    expect(find.text('마이 > 알림 설정에서 끌 수 있습니다.'), findsOneWidget);
    await tester.tap(find.text('동의하기'));
    expect(agreed, 1);
  });

  test('parsePolicySections', () {
    expect(parsePolicySections('머리말\n# 제1조\n본문'), [
      (title: null, body: '머리말'),
      (title: '제1조', body: '본문'),
    ]);
  });
}
