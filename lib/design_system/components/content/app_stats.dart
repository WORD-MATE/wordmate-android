import 'package:flutter/material.dart';

import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../navigation/app_tabs.dart';
import 'app_card.dart';

/// 숫자 지표 하나 — 이름(Caption 12, 흐린문자) 아래 값(Title 22 ExtraBold)과 단위(Caption 12, 보조문자).
///
/// Figma `Statistics/Summary`, `Battle/Lobby`, `Battle/Result`, `Social/Profile`의 지표 칸.
class AppStatItem extends StatelessWidget {
  const AppStatItem({super.key, required this.label, required this.value, this.unit, this.valueColor});

  final String label;

  /// 예: `150`, `82.1`, `+30`.
  final String value;

  /// 예: `개`, `%`, `/10`.
  final String? unit;

  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          Text(label, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: value, style: AppText.title22.copyWith(color: valueColor, height: 1)),
              if (unit != null)
                TextSpan(
                  text: unit!.startsWith('/') ? unit : ' $unit',
                  style: AppText.caption12.semiBold.copyWith(color: AppColors.textSecondary),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

/// [AppStatItem]을 같은 너비로 나란히 놓은 카드. [dividers]면 칸 사이에 세로선(1, 기본테두리).
class AppStatGroup extends StatelessWidget {
  const AppStatGroup({super.key, required this.items, this.dividers = false, this.card = true});

  final List<AppStatItem> items;
  final bool dividers;

  /// false면 카드 바탕 없이 지표만 그린다 (다른 카드 안에 넣을 때).
  final bool card;

  @override
  Widget build(BuildContext context) {
    final row = IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0 && dividers)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.s12),
                child: VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
              ),
            Expanded(child: items[i]),
          ],
        ],
      ),
    );
    return card ? AppCard(child: row) : row;
  }
}

/// Figma `App/Cards/Dashboard/Today-status`의 칸 하나 — 연속 학습 · 등급 · 오늘 XP.
///
/// 카드배경 · 반경 8 · 안쪽 12. 이름(Caption 12 Medium, 보조문자)과 아이콘,
/// 값(Title 18 ExtraBold) + 단위, [progress]가 있으면 아래 진행 막대.
class AppStatusTile extends StatelessWidget {
  const AppStatusTile({super.key, required this.label, required this.value, this.unit, this.icon, this.progress});

  final String label;
  final String value;
  final String? unit;

  /// 이름 앞 아이콘(14). 예: 불꽃, 메달.
  final Widget? icon;

  /// 0~1. 등급 경험치나 오늘 목표 XP.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              spacing: AppSpacing.s4,
              children: [
                if (icon != null) IconTheme.merge(data: const IconThemeData(size: 14), child: icon!),
                Flexible(
                  child: Text(label, style: AppText.caption12.medium.copyWith(color: AppColors.textSecondary), maxLines: 1),
                ),
              ],
            ),
            Gap.h(AppSpacing.s4),
            Text.rich(
              TextSpan(children: [
                TextSpan(text: value, style: AppText.title18.extraBold),
                if (unit != null)
                  TextSpan(text: unit, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
              ]),
            ),
            if (progress != null) ...[Gap.h(AppSpacing.s8), AppProgressBar(value: progress!)],
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Statistics/Summary` — 학습 요약 카드.
///
/// 제목(Body 15 Bold)과 기간 탭(오늘 · 주간 · 월간 · 전체), 아래 지표 세 칸(세로선으로 구분).
class AppStatisticsSummary extends StatelessWidget {
  const AppStatisticsSummary({
    super.key,
    required this.periods,
    required this.selectedPeriod,
    required this.onPeriodChanged,
    required this.items,
    this.title = '학습 요약',
  });

  final String title;
  final List<String> periods;
  final int selectedPeriod;
  final ValueChanged<int> onPeriodChanged;
  final List<AppStatItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(child: Semantics(header: true, child: Text(title, style: AppText.body15.bold))),
              Flexible(
                flex: 2,
                child: AppSegmentedTab(labels: periods, selectedIndex: selectedPeriod, onChanged: onPeriodChanged),
              ),
            ],
          ),
          AppStatGroup(items: items, dividers: true, card: false),
        ],
      ),
    );
  }
}
