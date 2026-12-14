import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/screen_section.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'home_models.dart';

/// 홈 화면의 이동 동작들.
class HomeActions {
  const HomeActions({
    required this.onNotifications,
    required this.onStudy,
    required this.onBattle,
    required this.onReview,
    required this.onWrongNotes,
    required this.onContinueStudy,
    required this.onAllPacks,
    required this.onMorningQuiz,
    required this.onClaimMission,
    required this.onRanking,
  });

  final VoidCallback onNotifications;
  final VoidCallback onStudy;
  final VoidCallback onBattle;
  final VoidCallback onReview;
  final VoidCallback onWrongNotes;
  final ValueChanged<ContinueStudy> onContinueStudy;
  final VoidCallback onAllPacks;
  final VoidCallback onMorningQuiz;
  final ValueChanged<DailyMission> onClaimMission;
  final VoidCallback onRanking;
}

/// Figma App-학생 `메인화면`.
///
/// 히어로 · 상태 타일 · 오늘 할 일 · 이어서 학습 · 오늘의 문장 · 일일 미션 · 주간 순위.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state, required this.actions, this.hasUnreadNotifications = false, this.onRefresh});

  final ViewState<HomeData> state;
  final HomeActions actions;
  final bool hasUnreadNotifications;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.home(actions: [
        AppIconButton(
          icon: AppIcons.notification,
          tooltip: '알림',
          showDot: hasUnreadNotifications,
          onPressed: actions.onNotifications,
        ),
      ]),
      body: ViewStateBuilder<HomeData>(
        state: state,
        onRetry: onRefresh,
        builder: (context, data) {
          final list = ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s32),
            children: [
              AppDashboardHero(
                title: '${data.userName}님, 오늘도\n단어 10개만 해볼까요?',
                onStudy: actions.onStudy,
                onBattle: actions.onBattle,
              ),
              Gap.h(AppSpacing.s12),
              _StatusTiles(data: data),
              if (data.reviewDueCount != null || data.wrongNoteCount != null)
                ScreenSection(
                  title: '오늘 할 일',
                  child: Row(
                    spacing: AppSpacing.s8,
                    children: [
                      if (data.reviewDueCount != null)
                        Expanded(
                          child: _TodoCard(
                            icon: AppIcons.reviewAgain,
                            iconColor: AppColors.info,
                            label: '오늘의 복습',
                            count: data.reviewDueCount!,
                            onTap: actions.onReview,
                          ),
                        ),
                      if (data.wrongNoteCount != null)
                        Expanded(
                          child: _TodoCard(
                            icon: AppIcons.wrongNotes,
                            iconColor: AppColors.error,
                            label: '오답노트',
                            count: data.wrongNoteCount!,
                            onTap: actions.onWrongNotes,
                          ),
                        ),
                    ],
                  ),
                ),
              if (data.continueStudy != null)
                ScreenSection(
                  title: '이어서 학습',
                  actionLabel: '전체 단어팩',
                  onAction: actions.onAllPacks,
                  child: _ContinueCard(study: data.continueStudy!, onTap: () => actions.onContinueStudy(data.continueStudy!)),
                ),
              if (data.morning != null) ...[
                Gap.h(AppSpacing.s20),
                _MorningCard(morning: data.morning!, onQuiz: actions.onMorningQuiz),
              ],
              if (data.missions != null && data.missions!.isNotEmpty)
                ScreenSection(
                  title: '일일 미션',
                  child: AppCard(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
                    child: Column(
                      children: [
                        for (final m in data.missions!) _MissionRow(mission: m, onClaim: () => actions.onClaimMission(m)),
                      ],
                    ),
                  ),
                ),
              if (data.ranking != null) ...[
                Gap.h(AppSpacing.s20),
                _RankingCard(ranking: data.ranking!, onMore: actions.onRanking),
              ],
            ],
          );
          return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, color: AppColors.primary, child: list);
        },
      ),
    );
  }
}

class _StatusTiles extends StatelessWidget {
  const _StatusTiles({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        if (data.streakDays != null)
          Expanded(
            child: AppStatusTile(
              label: '연속 학습',
              value: '${data.streakDays}',
              unit: '일',
              icon: const AppIcon(AppIcons.streak, size: 14, color: AppColors.error),
            ),
          ),
        if (data.level != null)
          Expanded(
            child: AppStatusTile(
              label: data.tierName ?? '레벨',
              value: 'Lv.${data.level}',
              icon: const AppIcon(AppIcons.medal, size: 14, color: AppColors.textTertiary),
              progress: data.levelProgress,
            ),
          ),
        Expanded(
          child: AppStatusTile(
            label: '오늘 XP',
            value: '${data.todayXp}',
            unit: '/${data.dailyXpGoal}',
            progress: data.dailyXpGoal == 0 ? null : (data.todayXp / data.dailyXpGoal).clamp(0, 1).toDouble(),
          ),
        ),
      ],
    );
  }
}

/// `오늘 할 일` 카드 — 아이콘 상자 · 이름 · 숫자 단어.
class _TodoCard extends StatelessWidget {
  const _TodoCard({required this.icon, required this.iconColor, required this.label, required this.count, required this.onTap});

  final AppIconData icon;
  final Color iconColor;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
                child: Padding(padding: const EdgeInsets.all(AppSpacing.s6), child: AppIcon(icon, size: 20, color: iconColor)),
              ),
              const Spacer(),
              const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
            ],
          ),
          Gap.h(AppSpacing.s16),
          Text(label, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          Gap.h(AppSpacing.s2),
          Text.rich(TextSpan(children: [
            TextSpan(text: '$count', style: AppText.title20.extraBold),
            TextSpan(text: ' 단어', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          ])),
        ],
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.study, required this.onTap});

  final ContinueStudy study;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = study.total == 0 ? 0.0 : study.answered / study.total;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s4,
        children: [
          Row(
            children: [
              Expanded(child: Text(study.title, style: AppText.body15.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
              const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
            ],
          ),
          Text(study.description, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
          Gap.h(AppSpacing.s12),
          Row(
            spacing: AppSpacing.s10,
            children: [
              Expanded(child: AppProgressBar(value: progress)),
              Text.rich(TextSpan(children: [
                TextSpan(text: '${study.answered}', style: AppText.caption12.bold),
                TextSpan(text: ' / ${study.total}', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
              ])),
            ],
          ),
        ],
      ),
    );
  }
}

/// `오늘의 문장` — 날짜 · 영어 문장(핵심어 밑줄) · `퀴즈 풀기`.
class _MorningCard extends StatelessWidget {
  const _MorningCard({required this.morning, required this.onQuiz});

  final MorningSentence morning;
  final VoidCallback onQuiz;

  @override
  Widget build(BuildContext context) {
    final style = AppText.title17.extraBold;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text('오늘의 문장 · ${morning.dateLabel}', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          Text.rich(TextSpan(style: style, children: underlineKeywords(morning.sentence, morning.keywords))),
          Align(
            alignment: Alignment.centerRight,
            child: AppChipButton(
              label: morning.completed ? '다시 풀기' : '퀴즈 풀기',
              variant: AppChipButtonVariant.primary,
              size: AppChipButtonSize.large,
              icon: AppIcons.chevronRight,
              onPressed: onQuiz,
            ),
          ),
        ],
      ),
    );
  }
}

/// [sentence]에서 [keywords]에 든 단어(대소문자 무시)에 밑줄을 긋는다.
List<TextSpan> underlineKeywords(String sentence, List<String> keywords) {
  if (keywords.isEmpty) return [TextSpan(text: sentence)];
  final pattern = RegExp(keywords.map(RegExp.escape).join('|'), caseSensitive: false);
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in pattern.allMatches(sentence)) {
    if (m.start > last) spans.add(TextSpan(text: sentence.substring(last, m.start)));
    spans.add(TextSpan(text: m.group(0), style: const TextStyle(decoration: TextDecoration.underline)));
    last = m.end;
  }
  if (last < sentence.length) spans.add(TextSpan(text: sentence.substring(last)));
  return spans;
}

class _MissionRow extends StatelessWidget {
  const _MissionRow({required this.mission, required this.onClaim});

  final DailyMission mission;
  final VoidCallback onClaim;

  @override
  Widget build(BuildContext context) {
    final done = mission.status == MissionStatus.claimable || mission.status == MissionStatus.claimed;
    final progress = mission.target == 0 ? 0.0 : (mission.progress / mission.target).clamp(0, 1).toDouble();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          _MissionCheck(done: done),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s6,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(mission.title, style: AppText.body14.semiBold)),
                    Text('${mission.progress}/${mission.target}', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
                AppProgressBar(value: progress),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 56),
            child: Align(
              alignment: Alignment.centerRight,
              widthFactor: 1,
              child: switch (mission.status) {
                MissionStatus.claimable => AppChipButton(
                    label: '+${mission.rewardXp} XP 받기',
                    variant: AppChipButtonVariant.primary,
                    onPressed: onClaim,
                  ),
                MissionStatus.claimed => Text('받음', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                _ => Text('+${mission.rewardXp} XP', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MissionCheck extends StatelessWidget {
  const _MissionCheck({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: done ? '완료' : '진행 중',
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? AppColors.primary : null,
          border: done ? null : Border.all(color: AppColors.borderInput, width: 1.5),
        ),
        child: done ? const AppIcon(AppIcons.check, size: 14, color: AppColors.onPrimary) : null,
      ),
    );
  }
}

/// 주간 학교 순위 카드 — 큰 순위와 변동, 내 위아래 순위.
class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.ranking, required this.onMore});

  final HomeRanking ranking;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final change = ranking.change;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              Text(ranking.rank == null ? '-위' : '${ranking.rank}위', style: AppText.heading24),
              if (change != null && change != 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: (change > 0 ? AppColors.info : AppColors.error).withValues(alpha: 0.12),
                    borderRadius: AppRadius.all(AppRadius.r4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6, vertical: AppSpacing.s2),
                    child: Text(
                      '${change > 0 ? '▲' : '▼'} ${change.abs()}',
                      style: AppText.caption11.bold.copyWith(color: change > 0 ? AppColors.info : AppColors.error),
                    ),
                  ),
                ),
              const Spacer(),
              AppChipButton(label: '전체 랭킹', variant: AppChipButtonVariant.plain, icon: AppIcons.chevronRight, onPressed: onMore),
            ],
          ),
          for (final e in ranking.entries)
            AppRankingMiniRow(rank: e.rank, name: e.name, xp: e.xp, xpChange: e.xpChange, isMe: e.isMe),
        ],
      ),
    );
  }
}
