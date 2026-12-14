import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/study/flashcard_screen.dart';
import 'package:wordmate/features/study/study_models.dart';
import 'package:wordmate/features/study/study_quiz_screen.dart';
import 'package:wordmate/features/study/study_result_screen.dart';
import 'package:wordmate/features/study/study_setup_screen.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _choice = StudyQuestion(
  number: 1,
  total: 10,
  contextLabel: '팩 · 4지선다',
  instruction: '알맞은 뜻을 고르세요',
  prompt: 'adapt',
  choices: ['적응하다', '나타나다', '감소하다', '일관된'],
);

void main() {
  testWidgets('StudySetupScreen은 방식을 고르고 옵션을 정해 시작한다', (tester) async {
    StudyOptions? started;
    await tester.pumpWidget(_app(StudySetupScreen(
      state: const ViewState.data(StudySetupData(packTitle: '팩', wordCount: 24)),
      onBack: () {},
      onStart: (o) => started = o,
    )));
    await tester.tap(find.text('다음'));
    await tester.pump();
    expect(find.text('출제 방향'), findsNothing);

    await tester.tap(find.text('4지선다'));
    await tester.pump();
    await tester.tap(find.text('다음'));
    await tester.pump();
    expect(find.text('출제 방향'), findsOneWidget);

    await tester.tap(find.text('20문항'));
    await tester.pump();
    await tester.tap(find.text('20문항 시작하기'));
    expect(started?.mode, StudyMode.choice);
    expect(started?.count, 20);
    expect(started?.shuffle, isTrue);
  });

  testWidgets('StudyQuizScreen은 보기를 고르면 알리고 채점 결과를 보여 준다', (tester) async {
    int? picked;
    await tester.pumpWidget(_app(StudyQuizScreen(
      question: const ViewState.data(_choice),
      onClose: () {},
      onNext: () {},
      onAnswerChoice: (i) => picked = i,
    )));
    await tester.tap(find.text('감소하다'));
    expect(picked, 2);

    await tester.pumpWidget(_app(StudyQuizScreen(
      question: const ViewState.data(_choice),
      feedback: const AnswerFeedback(correct: false, correctAnswer: '적응하다', selectedIndex: 2, correctIndex: 0),
      onClose: () {},
      onNext: () {},
    )));
    expect(find.text('아쉬워요, 오답노트에 담았어요'), findsOneWidget);
    expect(find.text('다음'), findsOneWidget);
  });

  testWidgets('직접 입력은 글자를 써야 확인이 켜지고 틀리면 정답을 보여 준다', (tester) async {
    const q = StudyQuestion(number: 10, total: 10, contextLabel: '팩', instruction: '뜻을 써 보세요', prompt: 'distinguish');
    String? sent;
    await tester.pumpWidget(_app(StudyQuizScreen(
      question: const ViewState.data(q),
      onClose: () {},
      onNext: () {},
      onAnswerText: (t) => sent = t,
    )));
    await tester.tap(find.text('확인'));
    expect(sent, isNull);
    await tester.enterText(find.byType(TextField), ' 구별하다 ');
    await tester.pump();
    await tester.tap(find.text('확인'));
    expect(sent, '구별하다');

    await tester.pumpWidget(_app(StudyQuizScreen(
      question: const ViewState.data(q),
      feedback: const AnswerFeedback(correct: false, correctAnswer: '구별하다'),
      onClose: () {},
      onNext: () {},
    )));
    expect(find.text('결과 보기'), findsOneWidget);
  });

  testWidgets('FlashcardScreen은 눌러서 뒤집는다', (tester) async {
    var known = 0;
    await tester.pumpWidget(_app(FlashcardScreen(
      card: const ViewState.data(Flashcard(number: 1, total: 10, contextLabel: '팩', frontLabel: '영어', front: 'decline', back: '감소하다')),
      onClose: () {},
      onKnown: () => known++,
      onUnknown: () {},
    )));
    expect(find.text('감소하다'), findsNothing);
    await tester.tap(find.text('decline'));
    await tester.pumpAndSettle();
    expect(find.text('감소하다'), findsOneWidget);
    await tester.tap(find.text('알아요'));
    expect(known, 1);
  });

  testWidgets('StudyResultScreen은 틀린 단어만 거른다', (tester) async {
    await tester.pumpWidget(_app(StudyResultScreen(
      state: const ViewState.data(StudyResult(
        contextLabel: '팩 · 4지선다',
        correctCount: 1,
        wrongCount: 1,
        xpGained: 1,
        words: [
          StudyResultWord(term: 'adapt', meaning: '적응하다', correct: true),
          StudyResultWord(term: 'attempt', meaning: '시도하다', correct: false),
        ],
      )),
      onClose: () {},
      onRetryWrong: () {},
      onRestart: () {},
      onHome: () {},
      onWrongNotes: () {},
    )));
    expect(find.text('조금만 더 하면 돼요'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('attempt'), 200);
    expect(find.text('adapt'), findsOneWidget);
    await tester.tap(find.byType(AppSwitch));
    await tester.pump();
    expect(find.text('adapt'), findsNothing);
    expect(find.text('attempt'), findsOneWidget);
  });

  test('resultHeadline', () {
    expect(resultHeadline(95), '완벽해요!');
    expect(resultHeadline(70), '잘했어요');
    expect(resultHeadline(50), '조금만 더 하면 돼요');
  });
}
