import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import 'ranking_screens.dart';

/// 랭킹 탭. 범위 탭 이름은 내 학년·반으로 정해지므로 서버 연결 뒤에 채운다.
Widget rankingTab(BuildContext context) => RankingScreen(
      scopes: const [],
      state: const ViewState.loading(),
      onQueryChanged: (_, _) {},
      onOpenUser: (e) => Navigator.of(context).pushNamed(AppRoutes.profile, arguments: e.userId),
      onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
    );

final Map<String, RouteBuilder> rankingRoutes = {
  AppRoutes.badges: (context, args) => BadgesScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onSetRepresentative: (_) {},
      ),
};
