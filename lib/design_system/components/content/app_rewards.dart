import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import 'app_card.dart';
import 'app_ranking.dart';

/// 메달 종류와 색 (Figma `App/Icons (new)` 메달, `Rewards/Badge-counts`).
enum AppMedal {
  gold('금', Palette.yellow02),
  silver('은', Palette.gray11),
  bronze('동', Palette.orange05),
  top10('상위 10%', Palette.blue01);

  const AppMedal(this.label, this.color);

  final String label;
  final Color color;
}

/// 메달 아이콘. 크기 기본 20.
class AppMedalIcon extends StatelessWidget {
  const AppMedalIcon(this.medal, {super.key, this.size});

  final AppMedal medal;
  final double? size;

  @override
  Widget build(BuildContext context) => AppIcon(AppIcons.medal, size: size, color: medal.color);
}

/// Figma `App/Rewards/Badge-counts` — 받은 메달 수 꼬리표 묶음.
///
/// 꼬리표: 보조배경 · 반경 4 · 높이 26 · 좌우 8. 메달 14 · 이름(Caption 12, 보조문자) · 개수(Caption 12 ExtraBold).
class AppBadgeCounts extends StatelessWidget {
  const AppBadgeCounts({super.key, required this.counts});

  final Map<AppMedal, int> counts;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s6,
      runSpacing: AppSpacing.s6,
      children: [
        for (final MapEntry(key: medal, value: count) in counts.entries)
          Semantics(
            label: '${medal.label} $count개',
            excludeSemantics: true,
            child: Container(
              height: 26,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r4)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s4,
                children: [
                  AppMedalIcon(medal, size: 14),
                  Text(medal.label, style: AppText.caption12.copyWith(color: AppColors.textSecondary, height: 1)),
                  Text('$count', style: AppText.caption12.extraBold.copyWith(height: 1)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// 왼쪽 아이콘 칸 — 40×40, 반경 6, 보조배경.
class _IconBox extends StatelessWidget {
  const _IconBox({required this.child, this.size = 40, this.color = AppColors.surfaceSubtle});

  final Widget child;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.all(AppRadius.r6)),
      child: child,
    );
  }
}

/// Figma `App/Rewards/Badge-item/Default|Representative` — 받은 배지 한 줄.
///
/// 아이콘 칸 40 · 간격 12. 이름 Body 14 Bold, 설명 Caption 12(흐린문자). 대표 배지면 오른쪽 `대표` 꼬리표.
class AppBadgeItem extends StatelessWidget {
  const AppBadgeItem({super.key, required this.medal, required this.title, this.subtitle, this.representative = false, this.onTap});

  final AppMedal medal;

  /// 예: `10월 5주차 주간 상위 10%`.
  final String title;

  /// 예: `최종 28위 · 11.02 받음`.
  final String? subtitle;

  final bool representative;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            _IconBox(child: AppMedalIcon(medal, size: 22)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            if (representative) const AppTag('대표', background: AppColors.primary, foreground: AppColors.onPrimary),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Rewards/XP-day-header` — XP 내역의 날짜 머리줄.
///
/// 날짜(Caption 12 SemiBold, 보조문자) · 그날 합계(Caption 12 ExtraBold). 위 16 · 아래 4.
class AppXpDayHeader extends StatelessWidget {
  const AppXpDayHeader({super.key, required this.date, required this.totalXp});

  /// 예: `11월 7일 (토)`.
  final String date;
  final int totalXp;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s16, bottom: AppSpacing.s4),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(child: Text(date, style: AppText.caption12.semiBold.copyWith(color: AppColors.textSecondary))),
            Text('+${formatThousands(totalXp)} XP', style: AppText.caption12.extraBold),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Rewards/XP-history-row` — XP를 얻은 기록 한 줄.
///
/// 아이콘 칸 36(반경 6) · 제목(Body 14 SemiBold, 한 줄) · 종류와 시각(Caption 12) · 얻은 XP(Body 15 ExtraBold). 아래 테두리.
class AppXpHistoryRow extends StatelessWidget {
  const AppXpHistoryRow({super.key, required this.title, required this.subtitle, required this.xp, this.icon = AppIcons.xpBook});

  /// 예: `수능 필수 영단어 Day 12 · 4지선다 10문항`.
  final String title;

  /// 예: `학습 · 07:40`.
  final String subtitle;

  final int xp;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          _IconBox(size: 36, child: AppIcon(icon, color: AppColors.info)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body14.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(subtitle, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          Text('+${formatThousands(xp)}', style: AppText.body15.extraBold, semanticsLabel: '${formatThousands(xp)} XP 획득'),
        ],
      ),
    );
  }
}

/// Figma `App/Rewards/Achievement-card/Achieved|In-progress` — 업적 카드.
///
/// 카드배경 · 반경 8 · 안쪽 16 · 간격 14. 아이콘 칸 44(달성 시 흰 배경). 이름 Body 15 Bold + 분류 Caption 11,
/// 설명 Caption 12(보조문자). 달성하면 날짜(Caption 11 Bold), 아니면 진행 막대와 `6/7`.
class AppAchievementCard extends StatelessWidget {
  const AppAchievementCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.current,
    required this.goal,
    this.category,
    this.achievedOn,
  });

  /// 업적 그림(이모지나 아이콘).
  final Widget icon;

  final String title;

  /// 예: `학습`, `오늘의 문장`.
  final String? category;

  final String description;
  final int current;
  final int goal;

  /// 예: `2026.11.07`. 있으면 달성한 업적으로 그린다.
  final String? achievedOn;

  bool get achieved => achievedOn != null;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s14,
          children: [
            Opacity(
              opacity: achieved ? 1 : 0.6,
              child: _IconBox(size: 44, color: achieved ? AppColors.background : AppColors.surfaceSubtle, child: icon),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  Text.rich(TextSpan(children: [
                    TextSpan(text: title, style: AppText.body15.bold),
                    if (category != null)
                      TextSpan(text: '  $category', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  ])),
                  Text(description, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                  Gap.h(AppSpacing.s6),
                  if (achieved)
                    Text('$achievedOn 달성', style: AppText.caption11.bold.copyWith(color: AppColors.textSecondary))
                  else
                    Row(
                      spacing: AppSpacing.s10,
                      children: [
                        Expanded(child: AppProgressBar(value: goal == 0 ? 0 : current / goal)),
                        Text('$current/$goal', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Rewards/Achievement-progress` — 업적 화면 맨 위의 달성 현황.
///
/// 카드배경. 왼쪽 `달성한 업적`(Caption 11)과 `6/11`(Title 22 + Caption 12), 오른쪽 진행 막대와 안내(Caption 11).
class AppAchievementProgress extends StatelessWidget {
  const AppAchievementProgress({super.key, required this.achieved, required this.total, this.description});

  final int achieved;
  final int total;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        spacing: AppSpacing.s20,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('달성한 업적', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                Text.rich(TextSpan(children: [
                  TextSpan(text: '$achieved', style: AppText.title22),
                  TextSpan(text: '/$total', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                ])),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s8,
              children: [
                AppProgressBar(value: total == 0 ? 0 : achieved / total),
                if (description != null)
                  Text(description!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 프로필의 업적 꼬리표 — 흰 배경 · 반경 4 · 높이 30 · 좌우 8. 그림 14와 이름(Caption 12 SemiBold).
class AppAchievementChip extends StatelessWidget {
  const AppAchievementChip({super.key, required this.icon, required this.label});

  final Widget icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.all(AppRadius.r4)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [
          IconTheme.merge(data: const IconThemeData(size: 14), child: icon),
          Text(label, style: AppText.caption12.semiBold.copyWith(height: 1)),
        ],
      ),
    );
  }
}
