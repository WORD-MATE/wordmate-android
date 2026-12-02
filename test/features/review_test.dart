import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/review/morning_screens.dart';
import 'package:wordmate/features/review/review_models.dart';
import 'package:wordmate/features/review/study_records_screen.dart';
import 'package:wordmate/features/review/wrong_notes_screen.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _notes = WrongNotesData(
  activeCount: 2,
  graduatedCount: 0,
  filters: [WrongNoteFilter(id: null, label: '전체', count: 2)],
  notes: [
    WrongNote(id: 'n1', quizTypeLabel: '영어 4지선다', term: 'alpha', meaning: '첫째', wrongCount: 3, footnote: '학습'),
    WrongNote(id: 'n2', quizTypeLabel: '영어 4지선다', term: 'beta', meaning: '둘째', wrongCount: 1, footnote: '대결'),
  ],
);

void main() {
  testWidgets('WrongNotesScreen은 카드를 고르면 선택 막대로 졸업시킨다', (tester) async {
    Set<String>? graduated;
    Set<String>? studied;
    await tester.pumpWidget(_app(WrongNotesScreen(
      state: const ViewState.data(_notes),
      actions: WrongNotesActions(
        onBack: () {},
        onQueryChanged: (_, _, _) {},
        onPickPack: () {},
        onPickPeriod: () {},
        onPickSource: () {},
        onStudy: (ids) => studied = ids,
        onGraduate: (ids) => graduated = ids,
        onDelete: (_) {},
        onOpen: (_) {},
      ),
    )));
    await tester.tap(find.text('전체 다시 풀기'));
    expect(studied, isEmpty);

    await tester.tap(find.bySemanticsLabel(RegExp('alpha 선택')));
    await tester.pump();
    expect(find.text('1개 선택'), findsOneWidget);
    expect(find.text('1개 다시 풀기'), findsOneWidget);
    await tester.tap(find.text('졸업').last);
    expect(graduated, {'n1'});
  });

  testWidgets('MorningScreen은 핵심 어휘를 넘기고 마지막에 퀴즈 풀기를 보여 준다', (tester) async {
    var quiz = 0;
    await tester.pumpWidget(_app(MorningScreen(
      state: const ViewState.data(MorningData(
        dateLabel: '11월 8일 토요일',
        sentence: 'Small habits shape us.',
        translation: '작은 습관이 우리를 만든다.',
        keywords: [MorningKeyword(term: 'habit', meaning: '습관'), MorningKeyword(term: 'shape', meaning: '형성하다')],
        quizSummary: '3문제 · +10 XP',
        completed: false,
      )),
      actions: MorningActions(
        onBack: () {},
        onListen: () {},
        onSpeakKeyword: (_) {},
        onToggleStar: (_) {},
        onStartQuiz: () => quiz++,
        onSaveKeywords: () {},
        onOpenPast: (_) {},
      ),
    )));
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.text('다음'));
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    await tester.tap(find.text('퀴즈 풀기'));
    expect(quiz, 1);
  });

  testWidgets('MorningQuizScreen은 채점 뒤 해설과 다음을 보여 준다', (tester) async {
    const q = MorningQuestion(number: 2, total: 3, typeLabel: '뜻 맞추기', question: '"shape"의 뜻은?', choices: ['모양을 그리다', '형성하다']);
    int? answered;
    await tester.pumpWidget(_app(MorningQuizScreen(
      question: const ViewState.data(q),
      onClose: () {},
      onAnswer: (i) => answered = i,
      onNext: () {},
    )));
    await tester.tap(find.text('모양을 그리다'));
    expect(answered, 0);
    await tester.pumpWidget(_app(MorningQuizScreen(
      question: const ViewState.data(q),
      feedback: const MorningFeedback(correct: false, selectedIndex: 0, correctIndex: 1, explanation: '해설'),
      onClose: () {},
      onAnswer: (_) {},
      onNext: () {},
    )));
    expect(find.text('오답이에요'), findsOneWidget);
    expect(find.text('다음'), findsOneWidget);
  });

  testWidgets('StudyRecordsScreen은 요약·달력·최근 기록을 그린다', (tester) async {
    StudyRecordSummary? opened;
    const record = StudyRecordSummary(
      id: 'r1',
      modeLabel: '4지선다',
      dateLabel: '11월 8일',
      title: '테스트 팩',
      accuracy: 85,
      detail: '20문제',
      wrongCount: 3,
    );
    await tester.pumpWidget(_app(StudyRecordsScreen(
      state: const ViewState.data(StudyRecordsData(
        studiedWords: 1500,
        solvedQuestions: 212,
        accuracy: 82.1,
        weekly: [1, 2, 0, 4, 2, 3, 0],
        streak: StreakCalendar(currentStreak: 4, bestStreak: 14, year: 2026, month: 11, studiedDays: {1, 2}, today: 8),
        recent: [record],
      )),
      onBack: () {},
      onPeriodChanged: (_) {},
      onMonthChanged: (_) {},
      onOpenRecord: (r) => opened = r,
    )));
    expect(find.text('1,500 개', findRichText: true), findsOneWidget);
    expect(find.text('4일 연속 학습 중'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('테스트 팩'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('테스트 팩'));
    expect(opened, record);
  });

  testWidgets('StudyRecordDetailScreen은 틀린 단어 수로 버튼을 만든다', (tester) async {
    await tester.pumpWidget(_app(StudyRecordDetailScreen(
      state: const ViewState.data(StudyRecordDetail(title: '팩', subtitle: '4지선다', words: [
        (term: 'a', meaning: '가', correct: true),
        (term: 'b', meaning: '나', correct: false),
      ])),
      onBack: () {},
      onRetryWrong: () {},
      onRestart: () {},
    )));
    expect(find.text('틀린 1개 다시 풀기'), findsOneWidget);
  });
}
