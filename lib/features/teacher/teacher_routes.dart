import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../my/my_routes.dart';
import '../word_packs/word_pack_routes.dart';
import 'class_select_screen.dart';
import 'teacher_models.dart';
import 'teacher_screens.dart';
import 'teacher_shell.dart';

// TODO(server): 로그인 응답의 역할(TEACHER)이면 담당 반이 없을 때 classSelect, 있으면 teacherMain으로 보낸다.

/// 교사 탭 화면. 단어팩·마이는 학생과 같은 화면을 쓴다.
final Map<TeacherTab, WidgetBuilder> teacherTabs = {
  TeacherTab.home: (context) => TeacherHomeScreen(
        state: const ViewState.loading(),
        actions: TeacherHomeActions(
          onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          onCreateBattle: () => Navigator.of(context).pushNamed(AppRoutes.battleCreate),
          onChangeClasses: () => Navigator.of(context).pushNamed(AppRoutes.classSelect),
          onOpenClass: (_) => TeacherShell.selectTab(context, TeacherTab.classroom),
          onMorning: () => Navigator.of(context).pushNamed(AppRoutes.morning),
        ),
      ),
  TeacherTab.wordPacks: wordPacksTab,
  TeacherTab.classroom: (context) => ClassDashboardScreen(
        classes: const ViewState.loading(),
        selectedClassId: null,
        period: DashboardPeriod.weekly,
        state: const ViewState.loading(),
        actions: ClassDashboardActions(
          onClassChanged: (_) {},
          onPeriodChanged: (_) {},
          onCreateBattle: () => Navigator.of(context).pushNamed(AppRoutes.battleCreate),
          onOpenStudent: (_) {},
          onSettings: () => Navigator.of(context).pushNamed(AppRoutes.settings),
          onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        ),
      ),
  TeacherTab.my: myTab,
};

final Map<String, RouteBuilder> teacherRoutes = {
  AppRoutes.teacherMain: (context, args) =>
      TeacherShell(tabs: teacherTabs, initialTab: args is TeacherTab ? args : TeacherTab.home),
  AppRoutes.classSelect: (context, args) => ClassSelectScreen(
        state: const ViewState.loading(),
        onBack: Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null,
        onSave: (_) {},
      ),
};
