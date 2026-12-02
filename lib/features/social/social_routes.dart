import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../../common/widgets/report_sheet.dart';
import 'friends_screen.dart';
import 'rewards_screens.dart';
import 'social_models.dart';

final Map<String, RouteBuilder> socialRoutes = {
  AppRoutes.friends: (context, args) => FriendsScreen(
        state: const ViewState.loading(),
        actions: FriendsActions(
          onBack: () => Navigator.of(context).pop(),
          onSearch: (_) {},
          onOpenProfile: (u) => Navigator.of(context).pushNamed(AppRoutes.profile, arguments: u.userId),
          onManage: (u) => showUnfriendSheet(context, name: u.name),
          onAccept: (_) {},
          onDecline: (_) {},
          onCancel: (_) {},
          onUnblock: (_) {},
          onRequest: (_) {},
        ),
      ),
  AppRoutes.profile: (context, args) => ProfileScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onFriendAction: (_) {},
        onBlock: (p) => showBlockSheet(context, name: p.name),
        onUnblock: (_) {},
        onReport: (p) => showReportSheet(context, title: '${p.name}님을 신고할까요?', reasons: ReportReason.battle),
      ),
  AppRoutes.achievements: (context, args) => AchievementsScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
      ),
  AppRoutes.xpHistory: (context, args) => XpHistoryScreen(
        state: const ViewState<XpHistoryData>.loading(),
        onBack: () => Navigator.of(context).pop(),
      ),
};
