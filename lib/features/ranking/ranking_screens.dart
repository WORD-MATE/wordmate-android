import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';

/// 랭킹 한 줄.
class RankingEntry {
  const RankingEntry({
    required this.userId,
    required this.rank,
    required this.name,
    required this.xp,
    this.subtitle,
    this.rankChange = 0,
    this.medal,
    this.isMe = false,
  });

  final String userId;
  final int rank;
  final String name;

  /// 예: `1학년 3반 · 실버`.
  final String? subtitle;
  final int xp;
  final int rankChange;

  /// 대표 배지.
  final AppMedal? medal;
  final bool isMe;
}

/// 랭킹 범위 탭 하나 (`SCHOOL`, `GRADE`, `CLASS`, `FRIENDS`).
class RankingScope {
  const RankingScope({required this.id, required this.label});

  final String id;

  /// 예: `학교 전체`, `2학년`, `2학년 2반`, `친구`.
  final String label;
}

enum RankingPeriod {
  weekly('주간'),
  monthly('월간'),
  allTime('전체');

  const RankingPeriod(this.label);

  final String label;
}

/// 랭킹 목록.
class RankingData {
  const RankingData({required this.entries, this.me, this.hidden = false});

  final List<RankingEntry> entries;

  /// 목록 밖에 있어도 아래에 고정해 보여 줄 내 순위.
  final RankingEntry? me;

  /// 랭킹 비공개로 내 순위가 빠졌는지.
  final bool hidden;
}

/// Figma App-학생 `랭킹 페이지`.
///
/// 범위 탭(학교·학년·반·친구) · 기간 탭(주간·월간·전체) · 1~3위 시상대 · 4위부터 목록 · 아래 고정 내 순위.
class RankingScreen extends StatefulWidget {
  const RankingScreen({
    super.key,
    required this.scopes,
    required this.state,
    required this.onQueryChanged,
    required this.onOpenUser,
    required this.onNotifications,
    this.hasUnreadNotifications = false,
    this.onRetry,
    this.onLoadMore,
  });

  final List<RankingScope> scopes;
  final ViewState<RankingData> state;
  final void Function(RankingScope scope, RankingPeriod period) onQueryChanged;
  final ValueChanged<RankingEntry> onOpenUser;
  final VoidCallback onNotifications;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  int _scope = 0;
  RankingPeriod _period = RankingPeriod.weekly;

  void _notify() {
    if (widget.scopes.isEmpty) return;
    widget.onQueryChanged(widget.scopes[_scope.clamp(0, widget.scopes.length - 1)], _period);
  }

  @override
  Widget build(BuildContext context) {
    final me = widget.state.dataOrNull?.me;
    return Scaffold(
      appBar: AppTopBar.title(title: '랭킹', actions: [
        AppIconButton(
          icon: AppIcons.notification,
          tooltip: '알림',
          showDot: widget.hasUnreadNotifications,
          onPressed: widget.onNotifications,
        ),
      ]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s8,
              children: [
                if (widget.scopes.length > 1)
                  AppSegmentedTab(
                    labels: [for (final s in widget.scopes) s.label],
                    selectedIndex: _scope.clamp(0, widget.scopes.length - 1),
                    onChanged: (i) {
                      setState(() => _scope = i);
                      _notify();
                    },
                  ),
                AppSegmentedTab(
                  labels: [for (final p in RankingPeriod.values) p.label],
                  selectedIndex: _period.index,
                  onChanged: (i) {
                    setState(() => _period = RankingPeriod.values[i]);
                    _notify();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ViewStateBuilder<RankingData>(
              state: widget.state,
              onRetry: widget.onRetry,
              isEmpty: (d) => d.entries.isEmpty,
              empty: const AppEmptyView(icon: AppIcons.trophy, title: '아직 순위가 없어요', message: '학습하고 대결해서 XP를 모아 보세요.'),
              builder: (context, d) {
                final podium = d.entries.where((e) => e.rank <= 3).toList();
                final rest = d.entries.where((e) => e.rank > 3).toList();
                AppPodiumColumn? col(int rank) {
                  final e = podium.where((p) => p.rank == rank).firstOrNull;
                  return e == null
                      ? null
                      : AppPodiumColumn(
                          rank: rank,
                          name: e.name,
                          subtitle: e.subtitle,
                          score: '${formatThousands(e.xp)} XP',
                          medal: e.medal == null ? null : AppMedalIcon(e.medal!, size: 14),
                        );
                }

                final first = col(1);
                return NotificationListener<ScrollNotification>(
                  onNotification: (n) {
                    if (widget.onLoadMore != null && n.metrics.extentAfter < 200) widget.onLoadMore!();
                    return false;
                  },
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
                    children: [
                      if (first != null)
                        Container(
                          padding: const EdgeInsets.fromLTRB(AppSpacing.s12, AppSpacing.s20, AppSpacing.s12, 0),
                          decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.all(AppRadius.r8)),
                          child: AppPodium(first: first, second: col(2), third: col(3)),
                        ),
                      Gap.h(AppSpacing.s12),
                      for (final e in rest) _row(e),
                    ],
                  ),
                );
              },
            ),
          ),
          if (me != null)
            Container(
              margin: const EdgeInsets.fromLTRB(AppSpacing.s12, 0, AppSpacing.s12, AppSpacing.s8),
              decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r8)),
              clipBehavior: Clip.antiAlias,
              child: _row(me),
            ),
        ],
      ),
    );
  }

  Widget _row(RankingEntry e) => AppRankingRow(
        rank: e.rank,
        name: e.name,
        subtitle: e.subtitle,
        xp: e.xp,
        rankChange: e.rankChange,
        isMe: e.isMe,
        medal: e.medal == null ? null : AppMedalIcon(e.medal!, size: 14),
        onTap: () => widget.onOpenUser(e),
      );
}

/// 받은 배지 하나.
class BadgeEntry {
  const BadgeEntry({
    required this.id,
    required this.medal,
    required this.title,
    required this.subtitle,
    required this.monthLabel,
    required this.weekly,
    this.representative = false,
  });

  final String id;
  final AppMedal medal;

  /// 예: `10월 5주차 주간 상위 10%`.
  final String title;

  /// 예: `최종 28위 · 11.02 받음`.
  final String subtitle;

  /// 묶음 제목. 예: `2026년 11월`.
  final String monthLabel;

  /// 주간 배지면 true, 월간이면 false.
  final bool weekly;
  final bool representative;
}

enum BadgeFilter {
  all('전체'),
  weekly('주간'),
  monthly('월간');

  const BadgeFilter(this.label);

  final String label;
}

/// Figma App-학생 `배지` — 받은 배지 수(메달별), 기간 탭, 달별 배지 목록. 누르면 대표 배지로 정한다.
class BadgesScreen extends StatefulWidget {
  const BadgesScreen({super.key, required this.state, required this.onBack, required this.onSetRepresentative, this.onRetry});

  final ViewState<List<BadgeEntry>> state;
  final VoidCallback onBack;
  final ValueChanged<BadgeEntry> onSetRepresentative;
  final VoidCallback? onRetry;

  @override
  State<BadgesScreen> createState() => _BadgesScreenState();
}

class _BadgesScreenState extends State<BadgesScreen> {
  BadgeFilter _filter = BadgeFilter.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '랭킹 배지', onBack: widget.onBack),
      body: ViewStateBuilder<List<BadgeEntry>>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, all) {
          final list = switch (_filter) {
            BadgeFilter.all => all,
            BadgeFilter.weekly => all.where((b) => b.weekly).toList(),
            BadgeFilter.monthly => all.where((b) => !b.weekly).toList(),
          };
          final groups = <String, List<BadgeEntry>>{};
          for (final b in list) {
            groups.putIfAbsent(b.monthLabel, () => []).add(b);
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s10,
                  children: [
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '받은 배지 ', style: AppText.body15.bold),
                      TextSpan(text: '${all.length}개', style: AppText.body15.extraBold),
                    ])),
                    AppBadgeCounts(counts: {for (final m in AppMedal.values) m: all.where((b) => b.medal == m).length}),
                    Text('누르면 대표 배지로 정해요. 대표 배지는 프로필과 랭킹 목록에 보여요.',
                        style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
              Gap.h(AppSpacing.s16),
              AppSegmentedTab(
                labels: [for (final f in BadgeFilter.values) f.label],
                selectedIndex: _filter.index,
                onChanged: (i) => setState(() => _filter = BadgeFilter.values[i]),
              ),
              if (list.isEmpty)
                const AppEmptyView(icon: AppIcons.medal, title: '아직 받은 배지가 없어요', message: '주간·월간 랭킹 상위 10%에 들면 배지를 받아요.'),
              for (final entry in groups.entries) ...[
                Gap.h(AppSpacing.s20),
                Text(entry.key, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                Gap.h(AppSpacing.s8),
                AppCard(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s4),
                  child: Column(
                    children: [
                      for (final b in entry.value)
                        AppBadgeItem(
                          medal: b.medal,
                          title: b.title,
                          subtitle: b.subtitle,
                          representative: b.representative,
                          onTap: () => widget.onSetRepresentative(b),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
