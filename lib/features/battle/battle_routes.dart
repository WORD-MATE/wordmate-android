import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../../common/widgets/report_sheet.dart';
import 'battle_home_screen.dart';
import 'battle_models.dart';
import 'battle_play_screens.dart';
import 'battle_room_screens.dart';

/// 대결 탭.
Widget battleTab(BuildContext context) => BattleHomeScreen(
      stats: const ViewState.loading(),
      actions: BattleHomeActions(
        // TODO(server): 매칭 대기열 등록 → 상대를 찾으면 대결 화면으로.
        onQuickMatch: () => showQuickMatchSheet(context),
        onCreateRoom: () => Navigator.of(context).pushNamed(AppRoutes.battleCreate),
        onJoinCode: () => Navigator.of(context).pushNamed(AppRoutes.battleJoin),
        onHistory: () => Navigator.of(context).pushNamed(AppRoutes.battleHistory),
        onOpenHistory: (_) {},
        onPractice: () {},
        onChallenge: () {},
        onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
      ),
    );

final Map<String, RouteBuilder> battleRoutes = {
  AppRoutes.battleHistory: (context, args) => BattleHistoryScreen(
        stats: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onOpen: (_) {},
      ),
  AppRoutes.battleCreate: (context, args) => BattleCreateScreen(
        onBack: () => Navigator.of(context).pop(),
        onPickPack: () => showBattlePackPicker(
          context,
          packs: ValueNotifier(const ViewState.loading()),
          onQueryChanged: (_, _) {},
        ),
        onCreate: (_) => Navigator.of(context).pushReplacementNamed(AppRoutes.battleLobby),
      ),
  AppRoutes.battleJoin: (context, args) => JoinCodeScreen(
        onBack: () => Navigator.of(context).pop(),
        onJoin: (_) => Navigator.of(context).pushReplacementNamed(AppRoutes.battleLobby),
      ),
  AppRoutes.battleLobby: (context, args) => BattleLobbyScreen(
        state: const ViewState.loading(),
        onLeave: () async {
          if (await showLeaveLobbySheet(context, amHost: false) && context.mounted) Navigator.of(context).pop();
        },
        onCopyCode: () {},
        onShare: () {},
        onKick: (_) {},
        onStart: () => Navigator.of(context).pushReplacementNamed(AppRoutes.battlePlay),
      ),
  AppRoutes.battlePlay: (context, args) => BattlePlayScreen(
        question: const ViewState.loading(),
        onAnswer: (_) {},
        onReact: (_) {},
        onLeave: () async {
          if (await showLeaveBattleSheet(context) && context.mounted) Navigator.of(context).pop();
        },
      ),
  AppRoutes.battleResult: (context, args) => BattleResultScreen(
        state: const ViewState.loading(),
        onClose: () => Navigator.of(context).pop(),
        onShare: () {},
        onReport: (p) => showReportSheet(context, title: '${p.name}님을 신고할까요?', reasons: ReportReason.battle),
        onWrongWords: () {},
      ),
  AppRoutes.battleWrongWords: (context, args) => BattleWrongWordsScreen(
        words: args is List<BattleWrongWord> ? args : const [],
        onBack: () => Navigator.of(context).pop(),
        onWrongNotes: () => Navigator.of(context).pushReplacementNamed(AppRoutes.wrongNotes),
      ),
};
