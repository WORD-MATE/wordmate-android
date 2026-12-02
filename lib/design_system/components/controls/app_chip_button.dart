import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// [AppChipButton]의 모양.
enum AppChipButtonVariant {
  /// 보조배경 위 기본문자. Figma `Chip-button`, `Chip-button-alt`.
  filled,

  /// 대표색 배경. 친구 요청 `수락`처럼 줄 안의 주요 동작.
  primary,

  /// 배경 없이 보조문자. Figma `Chip-button-share` (`결과 공유하기`).
  plain,
}

/// [AppChipButton]의 크기.
enum AppChipButtonSize {
  /// 높이 24 · 좌우 8 · Caption 12 SemiBold. Figma `Chip-button`.
  small,

  /// 높이 30 · 좌우 10 · Caption 12 Bold. 친구 행의 `친구`, `요청 취소`, `차단 해제`.
  medium,

  /// 높이 36 · 좌우 12 · Body 13 Bold. `CSV·엑셀 파일`, `코드 복사`.
  large,
}

/// Figma `App/Controls/Chip-button` 계열 — 아이콘과 짧은 이름의 작은 버튼. 반경 4, 간격 4~6.
///
/// [AppButton]보다 작고 최소 너비가 없어서 줄 안이나 카드 안에 넣는다.
class AppChipButton extends StatelessWidget {
  const AppChipButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppChipButtonVariant.filled,
    this.size = AppChipButtonSize.small,
  });

  final String label;
  final AppIconData? icon;

  /// null이면 비활성.
  final VoidCallback? onPressed;

  final AppChipButtonVariant variant;
  final AppChipButtonSize size;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (background, foreground) = switch (variant) {
      AppChipButtonVariant.filled => (AppColors.surfaceSubtle, AppColors.textPrimary),
      AppChipButtonVariant.primary => (AppColors.primary, AppColors.onPrimary),
      AppChipButtonVariant.plain => (Colors.transparent, AppColors.textSecondary),
    };
    final (height, padding, style, iconSize) = switch (size) {
      AppChipButtonSize.small => (24.0, AppSpacing.s8, AppText.caption12.semiBold, 14.0),
      AppChipButtonSize.medium => (30.0, AppSpacing.s10, AppText.caption12.bold, 14.0),
      AppChipButtonSize.large => (36.0, AppSpacing.s12, AppText.body13.bold, 16.0),
    };
    final fg = enabled ? foreground : AppColors.textTertiary;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled || variant == AppChipButtonVariant.plain ? background : AppColors.surfaceDisabled,
        borderRadius: AppRadius.all(AppRadius.r4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            height: height,
            padding: EdgeInsets.symmetric(horizontal: variant == AppChipButtonVariant.plain ? AppSpacing.s4 : padding),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: size == AppChipButtonSize.small ? AppSpacing.s4 : AppSpacing.s6,
              children: [
                if (icon != null) AppIcon(icon!, size: iconSize, color: fg),
                Text(
                  label,
                  style: (variant == AppChipButtonVariant.plain ? AppText.body13.medium : style)
                      .copyWith(color: fg, height: 1, letterSpacing: 0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
