import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// 원형 아바타. 사진이 없으면 사람 아이콘.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.size = 36, this.highlight = false});

  final double size;

  /// 내 순위처럼 강조할 때 대표색 배경.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: highlight ? AppColors.primary : AppColors.surfaceSubtle,
      ),
      alignment: Alignment.center,
      child: AppIcon(AppIcons.avatar, size: size * 0.55, color: highlight ? AppColors.onPrimary : AppColors.textTertiary),
    );
  }
}

/// Figma `App/Ranking/Row` — 순위 · 아바타 · 이름/소속 · 순위 변동 · XP.
class AppRankingRow extends StatelessWidget {
  const AppRankingRow({
    super.key,
    required this.rank,
    required this.name,
    required this.xp,
    this.subtitle,
    this.rankChange = 0,
    this.isMe = false,
    this.onTap,
  });

  final int rank;
  final String name;

  /// 예: `1학년 3반 · 실버`.
  final String? subtitle;

  final int xp;

  /// 양수면 상승, 음수면 하락, 0이면 표시하지 않음.
  final int rankChange;

  final bool isMe;
  final VoidCallback? onTap;

  static String _formatXp(int xp) =>
      xp.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

  @override
  Widget build(BuildContext context) {
    final up = rankChange > 0;
    return Material(
      color: isMe ? PaletteAlpha.lime02A18 : Colors.transparent,
      borderRadius: AppRadius.all(AppRadius.r8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s10),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              SizedBox(
                width: 24,
                child: Text('$rank', textAlign: TextAlign.center, style: AppText.body15.extraBold),
              ),
              AppAvatar(highlight: isMe),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.body15.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (subtitle != null)
                      Text(subtitle!, style: AppText.caption12.copyWith(color: AppColors.textTertiary), maxLines: 1),
                  ],
                ),
              ),
              if (rankChange != 0)
                Semantics(
                  label: up ? '$rankChange계단 상승' : '${-rankChange}계단 하락',
                  excludeSemantics: true,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(up ? AppIcons.rankUp : AppIcons.rankDown, color: up ? AppColors.error : AppColors.info),
                      Text('${rankChange.abs()}', style: AppText.caption12.semiBold.copyWith(color: up ? AppColors.error : AppColors.info)),
                    ],
                  ),
                ),
              Text('${_formatXp(xp)} XP', style: AppText.body14.bold),
            ],
          ),
        ),
      ),
    );
  }
}
