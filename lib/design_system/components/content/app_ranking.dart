import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import 'app_card.dart';

/// 천 단위 쉼표. `1549` → `1,549`.
String formatThousands(int value) =>
    value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');

/// 아바타. 사진이 없으면 사람 아이콘.
///
/// Figma의 아바타는 원이 아니라 둥근 사각형이다 — 비활성배경, 흐린문자 아이콘,
/// 반경은 24 이하 4 · 48 미만 6 · 그 이상 8.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, this.size = 36, this.highlight = false});

  final double size;

  /// 내 순위처럼 강조할 때 대표색 배경.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final radius = size <= 24
        ? AppRadius.r4
        : size < 48
            ? AppRadius.r6
            : AppRadius.r8;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: AppRadius.all(radius),
        color: highlight ? AppColors.primary : AppColors.surfaceDisabled,
      ),
      alignment: Alignment.center,
      child: AppIcon(AppIcons.avatar, size: size * 0.55, color: highlight ? AppColors.onPrimary : AppColors.textTertiary),
    );
  }
}

/// Figma `App/Social/User-link` — 아바타 36 · 이름(Body 14 Bold) · 소속(Caption 12, 흐린문자). 간격 10.
class AppUserLink extends StatelessWidget {
  const AppUserLink({super.key, required this.name, this.subtitle, this.onTap});

  final String name;

  /// 예: `1학년 3반 · 실버`.
  final String? subtitle;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.all(AppRadius.r6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s10,
        children: [
          const AppAvatar(),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  Text(subtitle!, style: AppText.caption12.copyWith(color: AppColors.textTertiary), maxLines: 1),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma `App/Ranking/Row` — 순위 · 아바타 · 이름/소속 · 순위 변동 · XP.
///
/// 위아래 12 · 간격 12 · 아래 테두리. 순위 Body 15 ExtraBold, XP 숫자 Body 15 ExtraBold + `XP` Caption 11.
/// 순위가 오르면 안내색 ▲, 내리면 오류색 ▼.
class AppRankingRow extends StatelessWidget {
  const AppRankingRow({
    super.key,
    required this.rank,
    required this.name,
    required this.xp,
    this.subtitle,
    this.rankChange = 0,
    this.isMe = false,
    this.medal,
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

  /// 이름 옆 대표 배지 (보통 `AppMedalIcon`).
  final Widget? medal;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final up = rankChange > 0;
    final changeColor = up ? AppColors.info : AppColors.error;
    return Material(
      color: isMe ? PaletteAlpha.lime02A18 : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8, vertical: AppSpacing.s12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              SizedBox(
                width: 20,
                child: Text('$rank', textAlign: TextAlign.center, style: AppText.body15.extraBold),
              ),
              AppAvatar(highlight: isMe),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: AppSpacing.s4,
                      children: [
                        Flexible(child: Text(name, style: AppText.body15.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        ?medal,
                        if (isMe) const AppTag('나', background: AppColors.primary, foreground: AppColors.onPrimary),
                      ],
                    ),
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
                      AppIcon(up ? AppIcons.rankUp : AppIcons.rankDown, color: changeColor),
                      Text('${rankChange.abs()}', style: AppText.caption12.bold.copyWith(color: changeColor)),
                    ],
                  ),
                ),
              _XpText(xp),
            ],
          ),
        ),
      ),
    );
  }
}

class _XpText extends StatelessWidget {
  const _XpText(this.xp);

  final int xp;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: formatThousands(xp), style: AppText.body15.extraBold),
        TextSpan(text: ' XP', style: AppText.caption11.semiBold.copyWith(color: AppColors.textTertiary)),
      ]),
      semanticsLabel: '${formatThousands(xp)} XP',
    );
  }
}

/// Figma `App/Ranking/Mini-row` — 홈 카드 안의 짧은 순위 한 줄.
///
/// 순위(Body 13 Bold) · 아바타 24 · 이름(Body 13) · XP(Body 13 ExtraBold) · 변동(Caption 11, 흐린문자).
class AppRankingMiniRow extends StatelessWidget {
  const AppRankingMiniRow({super.key, required this.rank, required this.name, required this.xp, this.xpChange, this.isMe = false});

  final int rank;
  final String name;
  final int xp;

  /// 이번 주에 늘어난 XP. 예: `38` → `+38`.
  final int? xpChange;

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      decoration: BoxDecoration(
        color: isMe ? AppColors.surfaceDisabled : null,
        borderRadius: AppRadius.all(AppRadius.r4),
      ),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          SizedBox(width: 20, child: Text('$rank', style: AppText.body13.bold)),
          const AppAvatar(size: 24),
          Expanded(child: Text(name, style: AppText.body13.medium, maxLines: 1, overflow: TextOverflow.ellipsis)),
          Text('${formatThousands(xp)} XP', style: AppText.body13.extraBold),
          if (xpChange != null)
            SizedBox(
              width: 32,
              child: Text(
                '+$xpChange',
                textAlign: TextAlign.right,
                style: AppText.caption11.semiBold.copyWith(color: AppColors.textTertiary),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma `App/Ranking/Podium-column` (+ `-first`) — 시상대 한 칸.
///
/// 아바타 52 · 이름(Body 14 Bold)과 메달 · 소속(Caption 11) · XP(Caption 12 Bold) · 받침대.
/// 받침대는 1위만 대표색이고 높이가 1위 104 · 2위 72 · 3위 56이다.
class AppPodiumColumn extends StatelessWidget {
  const AppPodiumColumn({super.key, required this.rank, required this.name, required this.score, this.subtitle, this.medal});

  final int rank;
  final String name;
  final String? subtitle;

  /// 받침대 위에 쓰는 점수. 예: `1,732 XP`, `1,320`.
  final String score;

  /// 이름 옆 메달 이모지나 아이콘.
  final Widget? medal;

  static double pedestalHeight(int rank) => switch (rank) {
        1 => 104,
        2 => 72,
        _ => 56,
      };

  @override
  Widget build(BuildContext context) {
    final first = rank == 1;
    return Semantics(
      label: '$rank위 $name $score',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppAvatar(size: first ? 56 : 52),
          Gap.h(AppSpacing.s8),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.s2,
            children: [
              Flexible(child: Text(name, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ?medal,
            ],
          ),
          if (subtitle != null) Text(subtitle!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
          Text(score, style: AppText.caption12.bold.copyWith(color: AppColors.textSecondary)),
          Gap.h(AppSpacing.s8),
          Container(
            height: pedestalHeight(rank),
            width: double.infinity,
            alignment: Alignment.center,
            color: first ? AppColors.primary : AppColors.surfaceDisabled,
            child: Text(
              '$rank',
              style: AppText.title22.copyWith(color: first ? AppColors.onPrimary : AppColors.textTertiary),
            ),
          ),
        ],
      ),
    );
  }
}

/// [AppPodiumColumn] 세 개를 2 · 1 · 3 순서로 바닥에 맞춰 놓는다 (Figma `Podium`, 대결 결과).
class AppPodium extends StatelessWidget {
  const AppPodium({super.key, required this.first, this.second, this.third});

  final AppPodiumColumn first;
  final AppPodiumColumn? second;
  final AppPodiumColumn? third;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSpacing.s4,
      children: [
        Expanded(child: second ?? const SizedBox()),
        Expanded(child: first),
        Expanded(child: third ?? const SizedBox()),
      ],
    );
  }
}
