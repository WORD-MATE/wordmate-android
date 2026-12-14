import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import 'morning_screens.dart';
import 'review_models.dart';
import 'study_records_screen.dart';
import 'wrong_notes_screen.dart';

final Map<String, RouteBuilder> reviewRoutes = {
  AppRoutes.wrongNotes: (context, args) => WrongNotesScreen(
    state: const ViewState.loading(),
    actions: WrongNotesActions(
      onBack: () => Navigator.of(context).pop(),
      onQueryChanged: (tab, filterId, sort) {},
      onPickPack: () {},
      onPickPeriod: () {},
      onPickSource: () {},
      onStudy: (_) => Navigator.of(context).pushNamed(AppRoutes.studyQuiz),
      onGraduate: (_) {},
      onDelete: (ids) => showWrongNoteDeleteSheet(context, count: ids.length),
      onOpen: (_) {},
    ),
  ),
  AppRoutes.morning: (context, args) => MorningScreen(
    state: const ViewState.loading(),
    actions: MorningActions(
      onBack: () => Navigator.of(context).pop(),
      onListen: () {},
      onSpeakKeyword: (_) {},
      onToggleStar: (_) {},
      onStartQuiz: () => Navigator.of(context).pushNamed(AppRoutes.morningQuiz),
      onSaveKeywords: () {},
      onOpenPast: (_) {},
    ),
  ),
  AppRoutes.morningQuiz: (context, args) =>
      MorningQuizScreen(question: const ViewState.loading(), onClose: () => Navigator.of(context).pop(), onAnswer: (_) {}, onNext: () {}),
  AppRoutes.studyRecords: (context, args) => StudyRecordsScreen(
    state: const ViewState.loading(),
    onBack: () => Navigator.of(context).pop(),
    onPeriodChanged: (_) {},
    onMonthChanged: (_) {},
    onOpenRecord: (r) => Navigator.of(context).pushNamed(AppRoutes.studyRecordDetail, arguments: r),
  ),
  AppRoutes.studyRecordDetail: (context, args) => StudyRecordDetailScreen(
    title: args is StudyRecordSummary ? args.title : null,
    state: const ViewState.loading(),
    onBack: () => Navigator.of(context).pop(),
    onRetryWrong: () {},
    onRestart: () {},
  ),
};
