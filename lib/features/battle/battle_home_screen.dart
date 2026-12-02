import 'dart:async';

import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'battle_models.dart';

/// 대결 탭 동작들.
class BattleHomeActions {
  const BattleHomeActions({
    required this.onQuickMatch,
    required this.onCreateRoom,
    required this.onJoinCode,
    required this.onHistory,
    required this.onOpenHistory,
    required this.onPractice,
    required this.onChallenge,
    required this.onNotifications,
  });

  final VoidCallback onQuickMatch;
  final VoidCallback onCreateRoom;
  final VoidCallback onJoinCode;
  final VoidCallback onHistory;
  final ValueChanged<BattleHistoryEntry> onOpenHistory;
  final VoidCallback onPractice;
  final VoidCallback onChallenge;
  final VoidCallback onNotifications;
}

/// Figma App-학생 `대결` — 빠른 대결 · 대결방 만들기 · 코드로 참가, 내 대결 기록, 혼자 연습하기.
class BattleHomeScreen extends StatelessWidget {
  const BattleHomeScreen({super.key, required this.stats, required this.actions, this.hasUnreadNotifications = false, this.onRetry});

  final ViewState<BattleStats> stats;
  final BattleHomeActions actions;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final a = actions;
    return Scaffold(
      appBar: AppTopBar.title(
        title: '대결',
        actions: [AppIconButton(icon: AppIcons.notification, tooltip: '알림', showDot: hasUnreadNotifications, onPressed: a.onNotifications)],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s32),
        children: [
          AppModeCard(
            icon: AppIcons.quickBattle,
            title: '빠른 대결',
            subtitle: '비슷한 실력의 친구와 1:1로 붙어요',
            highlighted: true,
            onTap: a.onQuickMatch,
          ),
          Gap.h(AppSpacing.s8),
          AppModeCard(icon: AppIcons.createRoom, title: '대결방 만들기', subtitle: '단어팩과 문항을 정하고 친구를 초대해요', onTap: a.onCreateRoom),
          Gap.h(AppSpacing.s8),
          AppModeCard(icon: AppIcons.joinCode, title: '코드로 참가', subtitle: '친구나 선생님이 알려준 6자리 코드', onTap: a.onJoinCode),
          Gap.h(AppSpacing.s20),
          ViewStateBuilder<BattleStats>(
            state: stats,
            onRetry: onRetry,
            builder: (context, s) => BattleRecordSection(stats: s, onMore: a.onHistory, onOpen: a.onOpenHistory, limit: 1),
          ),
          Gap.h(AppSpacing.s28),
          Text('혼자 연습하기', style: AppText.title18),
          Gap.h(AppSpacing.s12),
          AppModeCard(icon: AppIcons.practice, title: '연습 모드', subtitle: '대결 방식으로 혼자 풀기 · XP 없음', onTap: a.onPractice),
          Gap.h(AppSpacing.s8),
          AppModeCard(icon: AppIcons.streak, title: '오늘의 챌린지', subtitle: '모두 같은 10문제 · 하루 1회', onTap: a.onChallenge),
        ],
      ),
    );
  }
}

/// `내 대결 기록` 카드. [limit]개까지 지난 대결을 보여 주고 [onMore]가 있으면 `전체 기록`을 붙인다.
class BattleRecordSection extends StatelessWidget {
  const BattleRecordSection({super.key, required this.stats, required this.onOpen, this.onMore, this.limit});

  final BattleStats stats;
  final ValueChanged<BattleHistoryEntry> onOpen;
  final VoidCallback? onMore;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final history = limit == null ? stats.history : stats.history.take(limit!);
    return Stack(
      children: [
        AppBattleRecordCard(
          stats: [
            AppStatItem(label: '대결', value: '${stats.played}'),
            AppStatItem(label: '승률', value: '${stats.winRate}', unit: '%'),
            AppStatItem(label: '평균 정답률', value: '${stats.accuracy}', unit: '%'),
          ],
          history: [
            for (final h in history)
              AppBattleHistoryRow(
                rankLabel: h.rankLabel,
                title: h.title,
                subtitle: h.subtitle,
                score: h.score,
                highlight: h.rank == 1,
                onTap: () => onOpen(h),
              ),
          ],
        ),
        if (onMore != null)
          Positioned(
            top: AppSpacing.s8,
            right: AppSpacing.s8,
            child: AppChipButton(label: '전체 기록', icon: AppIcons.chevronRight, variant: AppChipButtonVariant.plain, onPressed: onMore),
          ),
      ],
    );
  }
}

/// Figma App-학생 `대결 기록`.
class BattleHistoryScreen extends StatelessWidget {
  const BattleHistoryScreen({super.key, required this.stats, required this.onBack, required this.onOpen, this.onRetry});

  final ViewState<BattleStats> stats;
  final VoidCallback onBack;
  final ValueChanged<BattleHistoryEntry> onOpen;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '대결 기록', onBack: onBack),
      body: ViewStateBuilder<BattleStats>(
        state: stats,
        onRetry: onRetry,
        isEmpty: (s) => s.played == 0,
        empty: const AppEmptyView(icon: AppIcons.quickBattle, title: '아직 대결 기록이 없어요', message: '빠른 대결로 첫 대결을 시작해 보세요.'),
        builder: (context, s) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s16, AppSpacing.s20, AppSpacing.s32),
          children: [BattleRecordSection(stats: s, onOpen: onOpen)],
        ),
      ),
    );
  }
}

/// Figma App-학생 `빠른대결` 시트 — 기다린 초를 세고, 60초가 지나면 스스로 닫힌다.
///
/// 상대를 찾으면 바깥에서 `Navigator.pop(context, true)`로 닫는다. 취소하거나 시간이 지나면 false.
Future<bool> showQuickMatchSheet(BuildContext context, {int timeoutSeconds = 60}) async {
  final matched = await showAppSheet<bool>(context, builder: (context) => _MatchingView(timeoutSeconds: timeoutSeconds));
  return matched ?? false;
}

class _MatchingView extends StatefulWidget {
  const _MatchingView({required this.timeoutSeconds});

  final int timeoutSeconds;

  @override
  State<_MatchingView> createState() => _MatchingViewState();
}

class _MatchingViewState extends State<_MatchingView> {
  int _elapsed = 1;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_elapsed >= widget.timeoutSeconds) {
        _timer.cancel();
        Navigator.of(context).pop(false);
        return;
      }
      setState(() => _elapsed++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text('상대를 찾고 있어요', style: AppText.title18)),
        Gap.h(AppSpacing.s32),
        Text('$_elapsed', textAlign: TextAlign.center, style: AppText.heading28, semanticsLabel: '$_elapsed초'),
        Gap.h(AppSpacing.s32),
        Text(
          '${widget.timeoutSeconds}초 안에 상대가 없으면 자동으로 취소돼요',
          textAlign: TextAlign.center,
          style: AppText.caption12.copyWith(color: AppColors.textTertiary),
        ),
        Gap.h(AppSpacing.s12),
        AppButton(label: '매칭 취소', variant: AppButtonVariant.secondary, expanded: true, onPressed: () => Navigator.of(context).pop(false)),
      ],
    );
  }
}
