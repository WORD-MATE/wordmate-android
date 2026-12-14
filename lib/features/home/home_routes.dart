import 'package:flutter/material.dart';

import '../../app/main_shell.dart';
import '../../app/routes.dart';
import '../../common/view_state.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';

/// 메인 홈 탭. 이동은 연결하고 데이터는 서버 연결 전이라 로딩 상태.
Widget homeTab(BuildContext context) => HomeScreen(
      state: const ViewState.loading(),
      actions: HomeActions(
        onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        onStudy: () => MainShell.selectTab(context, MainTab.wordPacks),
        onBattle: () => MainShell.selectTab(context, MainTab.battle),
        onReview: () {},
        onWrongNotes: () => Navigator.of(context).pushNamed(AppRoutes.wrongNotes),
        onContinueStudy: (_) {},
        onAllPacks: () => MainShell.selectTab(context, MainTab.wordPacks),
        onMorningQuiz: () => Navigator.of(context).pushNamed(AppRoutes.morning),
        onClaimMission: (_) {},
        onRanking: () => MainShell.selectTab(context, MainTab.ranking),
      ),
    );

final Map<String, RouteBuilder> homeRoutes = {
  AppRoutes.notifications: (context, args) => NotificationsScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onOpen: (_) {},
        onReadAll: () {},
        onSettings: () {},
      ),
};
