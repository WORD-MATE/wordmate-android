import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// Figma `Wordmate/Controls/Button`의 Variant.
///
/// Figma의 `Muted`는 비활성 상태라 별도 종류가 아니라 [AppButton.onPressed]가
/// null일 때 자동으로 적용된다.
enum AppButtonVariant {
  /// 대표색 배경. 화면의 주요 동작.
  primary,

  /// Figma `Default`. 보조배경 위 기본문자.
  secondary,

  /// 삭제·신고처럼 되돌리기 어려운 동작.
  danger,
}

enum AppButtonSize {
  /// 높이 48, 반경 6, 좌우 20, Body 15 Bold.
  large,

  /// 높이 36, 반경 4, 좌우 14, 최소 너비 96, Body 13 Bold.
  small,
}

/// Figma "05 · Actions & Inputs" 버튼.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.leadingIcon,
    this.trailingIcon,
    this.expanded = false,
  });

  final String label;

  /// null이면 비활성(Figma `Muted`).
  final VoidCallback? onPressed;

  final AppButtonVariant variant;
  final AppButtonSize size;
  final AppIconData? leadingIcon;
  final AppIconData? trailingIcon;

  /// true면 가로를 꽉 채운다.
  final bool expanded;

  bool get _enabled => onPressed != null;

  ({Color background, Color foreground}) get _colors {
    if (!_enabled && variant != AppButtonVariant.danger) {
      return (background: AppColors.surfaceDisabled, foreground: AppColors.textTertiary);
    }
    return switch (variant) {
      AppButtonVariant.primary => (background: AppColors.primary, foreground: AppColors.onPrimary),
      AppButtonVariant.secondary => (background: AppColors.surfaceSubtle, foreground: AppColors.textPrimary),
      AppButtonVariant.danger => (background: AppColors.error, foreground: Palette.gray01),
    };
  }

  @override
  Widget build(BuildContext context) {
    final large = size == AppButtonSize.large;
    final colors = _colors;
    final radius = AppRadius.all(large ? AppRadius.r6 : AppRadius.r4);
    final textStyle = (large ? AppText.body15 : AppText.body13).bold.copyWith(color: colors.foreground, letterSpacing: 0);

    Widget button = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: large ? 48 : 36,
        maxHeight: large ? 48 : 36,
        minWidth: large ? 0 : 96,
      ),
      child: Material(
        color: colors.background,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: large ? AppSpacing.s20 : AppSpacing.s14),
            child: IconTheme.merge(
              data: IconThemeData(color: colors.foreground),
              child: Row(
                mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppSpacing.s8,
                children: [
                  if (leadingIcon != null) AppIcon(leadingIcon!),
                  Flexible(child: Text(label, style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  if (trailingIcon != null) AppIcon(trailingIcon!),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Figma: 비활성 Danger는 색을 바꾸지 않고 불투명도 35%.
    if (!_enabled && variant == AppButtonVariant.danger) {
      button = Opacity(opacity: 0.35, child: button);
    }
    if (expanded) button = SizedBox(width: double.infinity, child: button);
    return Semantics(button: true, enabled: _enabled, child: button);
  }
}

/// Figma `Wordmate/Controls/Icon-button` — 40×40, 반경 6.
///
/// [badgeCount]가 1 이상이면 오른쪽 위에 알림 개수를 표시하고,
/// 개수 없이 새 알림만 알릴 때는 [showDot]으로 빨간 점(지름 8)을 찍는다
/// (Figma `Top-bar/Home`의 알림 아이콘).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.color = AppColors.textPrimary,
    this.badgeCount = 0,
    this.showDot = false,
  });

  final AppIconData icon;
  final VoidCallback? onPressed;

  /// 접근성 이름. Figma 레이어 이름(예: "뒤로", "발음 듣기")과 같게 쓴다.
  final String tooltip;

  final Color color;
  final int badgeCount;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: badgeCount > 0
            ? '$tooltip, 알림 $badgeCount개 안 읽음'
            : showDot
                ? '$tooltip, 새 알림 있음'
                : tooltip,
        child: SizedBox.square(
          dimension: 40,
          child: Material(
            type: MaterialType.transparency,
            borderRadius: AppRadius.all(AppRadius.r6),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AppIcon(icon, color: onPressed == null ? AppColors.textTertiary : color),
                  if (badgeCount > 0)
                    Positioned(top: 4, right: 2, child: _CountBadge(badgeCount))
                  else if (showDot)
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.notification, shape: BoxShape.circle),
                        child: SizedBox.square(dimension: 8),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 16),
        height: 16,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        decoration: BoxDecoration(color: AppColors.notification, borderRadius: AppRadius.all(AppRadius.r8)),
        alignment: Alignment.center,
        child: Text(
          count > 99 ? '99+' : '$count',
          style: AppText.caption11.bold.copyWith(color: Palette.gray01, height: 1, letterSpacing: 0),
        ),
      ),
    );
  }
}
