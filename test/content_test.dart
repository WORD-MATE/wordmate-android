import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

Widget _app(Widget child) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(20), child: child)),
    );

void main() {
  testWidgets('AppWordPackCard는 단어 수·제목·진행률을 보여 주고 완료 표시를 한다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_app(Column(children: [
      AppWordPackCard(
        title: '수능 필수 영단어 Day 12',
        description: '고2 수준 핵심 어휘 24개',
        wordCount: 24,
        progress: 0.58,
        onTap: () => taps++,
      ),
      const AppWordPackCard(title: '완료한 팩', wordCount: 10, progress: 1),
    ])));
    expect(find.text('24단어'), findsOneWidget);
    expect(find.text('58%'), findsOneWidget);
    expect(find.text('완료'), findsOneWidget);
    await tester.tap(find.text('수능 필수 영단어 Day 12'));
    expect(taps, 1);
  });

  testWidgets('AppVocabularyRow는 뜻을 가리고 즐겨찾기를 바꾼다', (tester) async {
    var revealed = 0;
    var starred = 0;
    await tester.pumpWidget(_app(AppVocabularyRow(
      term: 'abandon',
      meaning: '버리다, 포기하다',
      status: '암기 완료',
      meaningHidden: true,
      onRevealMeaning: () => revealed++,
      onSpeak: () {},
      onToggleStar: () => starred++,
    )));
    expect(find.text('버리다, 포기하다'), findsNothing);
    await tester.tap(find.bySemanticsLabel('뜻 보기'));
    await tester.tap(find.byIcon(AppIcons.starOutline.icon));
    expect(revealed, 1);
    expect(starred, 1);
  });

  testWidgets('AppResultWordRow는 맞음/틀림을 표시한다', (tester) async {
    await tester.pumpWidget(_app(const Column(children: [
      AppResultWordRow(term: 'adapt', meaning: '적응하다', correct: true),
      AppResultWordRow(term: 'accurate', meaning: '정확한', correct: false, example: 'Be accurate.'),
    ])));
    expect(find.bySemanticsLabel(RegExp('^맞음')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^틀림')), findsOneWidget);
    expect(find.text('Be accurate.'), findsOneWidget);
  });

  testWidgets('AppAnswerOption은 최소 높이 56이고 상태별 아이콘을 보여 준다', (tester) async {
    int? picked;
    await tester.pumpWidget(_app(Column(children: [
      AppAnswerOption(index: 1, label: '적응하다', state: AppAnswerState.idle, onTap: () => picked = 1),
      const AppAnswerOption(index: 2, label: '정확한', state: AppAnswerState.correct),
      const AppAnswerOption(index: 3, label: '유연한', state: AppAnswerState.incorrect),
    ])));
    expect(tester.getSize(find.byType(AppAnswerOption).first).height, greaterThanOrEqualTo(56));
    expect(find.byIcon(AppIcons.check.icon), findsOneWidget);
    expect(find.byIcon(AppIcons.close.icon), findsOneWidget);
    await tester.tap(find.text('적응하다'));
    expect(picked, 1);
  });

  testWidgets('AppQuestionCard와 AppFeedbackPanel', (tester) async {
    var next = 0;
    await tester.pumpWidget(_app(Column(children: [
      AppQuestionCard(instruction: '알맞은 뜻을 고르세요', prompt: 'flexible', hint: '파생어 flexibility', onSpeak: () {}),
      AppFeedbackPanel(correct: true, message: '정답이에요!', onNext: () => next++),
    ])));
    expect(find.text('flexible'), findsOneWidget);
    await tester.tap(find.text('다음'));
    expect(next, 1);
  });

  testWidgets('AppRankingRow는 XP를 천 단위로 끊고 순위 변동을 보여 준다', (tester) async {
    await tester.pumpWidget(_app(const AppRankingRow(
      rank: 4,
      name: '양지우',
      subtitle: '1학년 3반 · 실버',
      xp: 1549,
      rankChange: 3,
    )));
    expect(find.text('1,549 XP'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('3계단 상승')), findsOneWidget);
  });
}
