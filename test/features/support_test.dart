import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/support/support_models.dart';
import 'package:wordmate/features/support/support_screens.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  testWidgets('NoticesScreen은 고정 공지를 먼저 보여 준다', (tester) async {
    await tester.pumpWidget(_app(NoticesScreen(
      state: const ViewState.data([
        NoticeSummary(id: '1', title: '일반 공지', date: '2026.10.14'),
        NoticeSummary(id: '2', title: '점검 안내', date: '2026.11.02', pinned: true),
      ]),
      onBack: () {},
      onOpen: (_) {},
    )));
    final pinned = tester.getTopLeft(find.text('점검 안내')).dy;
    final normal = tester.getTopLeft(find.text('일반 공지')).dy;
    expect(pinned < normal, isTrue);
  });

  testWidgets('1:1 문의는 유형·제목·내용 10자를 채워야 보낸다', (tester) async {
    InquiryInput? sent;
    await tester.pumpWidget(_app(SupportScreen(
      faqs: const ViewState.data([]),
      inquiries: const ViewState.data([]),
      onBack: () {},
      onSubmit: (i) => sent = i,
    )));
    await tester.tap(find.text('1:1 문의 0'));
    await tester.pump();
    await tester.tap(find.text('문의하기'));
    await tester.pump();
    await tester.enterText(find.byType(EditableText).first, '제목');
    await tester.enterText(find.byType(EditableText).last, '1234567890');
    await tester.tap(find.text('보내기'));
    expect(sent, isNull);
    await tester.tap(find.text('선택해 주세요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('계정').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('보내기'));
    await tester.tap(find.text('보내기'));
    expect(sent?.type, InquiryType.account);
    expect(sent?.body, '1234567890');
  });

  testWidgets('InquiryCard는 눌렀을 때 답변을 보여 준다', (tester) async {
    await tester.pumpWidget(_app(const Scaffold(
      body: InquiryCard(
        inquiry: Inquiry(id: '1', type: InquiryType.bug, title: '앱이 멈춰요', body: '학습 중 멈춤', date: '11.02', answer: '고쳤어요'),
      ),
    )));
    expect(find.text('고쳤어요'), findsNothing);
    await tester.tap(find.text('앱이 멈춰요'));
    await tester.pump();
    expect(find.text('고쳤어요'), findsOneWidget);
    expect(find.text('답변 완료'), findsOneWidget);
  });
}
