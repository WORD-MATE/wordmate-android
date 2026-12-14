import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'social_models.dart';

/// Figma App-학생 업적 (`전체`) — 달성 진행률과 업적 카드.
class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key, required this.state, required this.onBack, this.onRetry});

  final ViewState<List<Achievement>> state;
  final VoidCallback onBack;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '업적', onBack: onBack),
      body: ViewStateBuilder<List<Achievement>>(
        state: state,
        onRetry: onRetry,
        builder: (context, list) {
          // 달성한 업적을 뒤로, 진행률이 높은 순으로.
          final sorted = [...list]..sort((a, b) {
              if (a.achieved != b.achieved) return a.achieved ? 1 : -1;
              return (b.current / b.goal).compareTo(a.current / a.goal);
            });
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              AppAchievementProgress(achieved: list.where((a) => a.achieved).length, total: list.length),
              Gap.h(AppSpacing.s12),
              for (final a in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: AppAchievementCard(
                    icon: AppIcon(a.achieved ? AppIcons.completed : AppIcons.medal, size: 22,
                        color: a.achieved ? AppColors.primary : AppColors.textTertiary),
                    title: a.title,
                    description: a.description,
                    category: a.category,
                    current: a.current,
                    goal: a.goal,
                    achievedOn: a.achievedOn,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Figma App-학생 `XP 적립내역` — 누적 XP, 오늘 얻은 XP(하루 한도), 출처 탭, 날짜별 내역.
class XpHistoryScreen extends StatefulWidget {
  const XpHistoryScreen({super.key, required this.state, required this.onBack, this.onRetry, this.onLoadMore});

  final ViewState<XpHistoryData> state;
  final VoidCallback onBack;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;

  @override
  State<XpHistoryScreen> createState() => _XpHistoryScreenState();
}

class _XpHistoryScreenState extends State<XpHistoryScreen> {
  XpSource _source = XpSource.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: 'XP 적립 내역', onBack: widget.onBack),
      body: ViewStateBuilder<XpHistoryData>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, d) {
          final days = [
            for (final day in d.days)
              XpDay(
                dateLabel: day.dateLabel,
                entries: [for (final e in day.entries) if (_source == XpSource.all || e.source == _source) e],
              ),
          ].where((day) => day.entries.isNotEmpty).toList();
          return NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (widget.onLoadMore != null && n.metrics.extentAfter < 200) widget.onLoadMore!();
              return false;
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s4,
                    children: [
                      Text('누적 XP', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                      Text(formatThousands(d.totalXp), style: AppText.heading28),
                      Gap.h(AppSpacing.s12),
                      Row(
                        children: [
                          Expanded(child: Text('오늘 얻은 XP', style: AppText.body13.bold)),
                          Text('${d.todayXp} / ${d.dailyCap}', style: AppText.body13.bold),
                        ],
                      ),
                      AppProgressBar(value: d.dailyCap == 0 ? 0 : (d.todayXp / d.dailyCap).clamp(0, 1).toDouble()),
                      Gap.h(AppSpacing.s4),
                      Text('하루에 받을 수 있는 XP는 최대 ${d.dailyCap}이에요. 같은 친구와는 하루 3번까지만 대결 XP가 쌓여요.',
                          style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                Gap.h(AppSpacing.s16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: IntrinsicWidth(
                    child: AppSegmentedTab(
                      labels: [for (final s in XpSource.values) s.label],
                      selectedIndex: _source.index,
                      onChanged: (i) => setState(() => _source = XpSource.values[i]),
                    ),
                  ),
                ),
                if (days.isEmpty) const AppEmptyView(icon: AppIcons.lightning, title: '아직 쌓인 XP가 없어요'),
                for (final day in days) ...[
                  Gap.h(AppSpacing.s16),
                  AppXpDayHeader(date: day.dateLabel, totalXp: day.total),
                  Gap.h(AppSpacing.s8),
                  AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s4),
                    child: Column(
                      children: [
                        for (final e in day.entries)
                          AppXpHistoryRow(title: e.title, subtitle: e.subtitle, xp: e.xp, icon: _icon(e.source)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  static AppIconData _icon(XpSource s) => switch (s) {
        XpSource.battle => AppIcons.lightning,
        XpSource.morning => AppIcons.sentence,
        XpSource.mission => AppIcons.practice,
        _ => AppIcons.xpBook,
      };
}
