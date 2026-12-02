import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../../common/widgets/report_sheet.dart';
import 'word_add_screen.dart';
import 'word_pack_detail_screen.dart';
import 'word_pack_list_screen.dart';
import 'word_pack_models.dart';
import 'word_pack_sheets.dart';

/// 단어팩 탭.
Widget wordPacksTab(BuildContext context) => WordPackListScreen(
      packs: const ViewState.loading(),
      categories: const [],
      onQueryChanged: (tab, categoryId, query) {},
      onOpenPack: (p) => Navigator.of(context).pushNamed(AppRoutes.wordPackDetail, arguments: p),
      onCreatePack: () => showWordPackFormSheet(context),
      onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
    );

final Map<String, RouteBuilder> wordPackRoutes = {
  AppRoutes.wordPackDetail: (context, args) {
    final summary = args is WordPackSummary ? args : null;
    return WordPackDetailScreen(
      title: summary?.title,
      pack: const ViewState.loading(),
      words: const ViewState.loading(),
      actions: WordPackDetailActions(
        onBack: () => Navigator.of(context).pop(),
        onStudy: () => Navigator.of(context).pushNamed(AppRoutes.studySetup, arguments: summary?.id),
        onSpeak: (_) {},
        onToggleStar: (_) {},
        onAddWords: () => Navigator.of(context).pushNamed(AppRoutes.wordAdd, arguments: summary?.id),
        onEditWord: (w) => showWordEditSheet(context, term: w.term, meaning: w.meaning),
        onDeleteWord: (_) {},
        onShare: () {},
        onEditPack: () => showWordPackFormSheet(context, name: summary?.title ?? '', description: summary?.description ?? ''),
        onDeletePack: () => showWordPackDeleteSheet(context, title: summary?.title ?? '', wordCount: summary?.wordCount ?? 0),
        onReport: () => showReportSheet(context, title: "'${summary?.title ?? ''}' 단어팩을 신고할까요?"),
      ),
    );
  },
  AppRoutes.wordAdd: (context, args) => WordAddScreen(
        onBack: () => Navigator.of(context).pop(),
        onAdd: (_) {},
        onImportFile: () {},
        onImportPhoto: () {},
      ),
};
