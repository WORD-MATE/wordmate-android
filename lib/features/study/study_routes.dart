import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import 'flashcard_screen.dart';
import 'study_models.dart';
import 'study_quiz_screen.dart';
import 'study_result_screen.dart';
import 'study_setup_screen.dart';

/// 학습 중 닫기: 멈출지 물어보고 그만하면 학습 화면을 닫는다.
Future<void> _confirmQuit(BuildContext context) async {
  // TODO(server): 지금까지 푼 문항 수를 세션에서 받는다.
  final stop = await showStudyQuitSheet(context, answered: 0);
  if (stop && context.mounted) Navigator.of(context).pop();
}

final Map<String, RouteBuilder> studyRoutes = {
  AppRoutes.studySetup: (context, args) => StudySetupScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onStart: (options) => Navigator.of(context).pushReplacementNamed(
          options.mode == StudyMode.flashcard ? AppRoutes.flashcard : AppRoutes.studyQuiz,
          arguments: options,
        ),
      ),
  AppRoutes.studyQuiz: (context, args) => StudyQuizScreen(
        question: const ViewState.loading(),
        onClose: () => _confirmQuit(context),
        onNext: () {},
      ),
  AppRoutes.flashcard: (context, args) => FlashcardScreen(
        card: const ViewState.loading(),
        onClose: () => _confirmQuit(context),
        onKnown: () {},
        onUnknown: () {},
      ),
  AppRoutes.studyResult: (context, args) => StudyResultScreen(
        state: const ViewState.loading(),
        onClose: () => Navigator.of(context).pop(),
        onRetryWrong: () {},
        onRestart: () {},
        onHome: () => AppRouter.toMain(context),
        onWrongNotes: () => Navigator.of(context).pushReplacementNamed(AppRoutes.wrongNotes),
      ),
};
