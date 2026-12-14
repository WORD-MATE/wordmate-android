import 'package:flutter/material.dart';

import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// Figma `App/Cards/*` 공통 바탕 — 카드배경, 반경 8, 안쪽 16.
class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(AppSpacing.s16)});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.all(AppRadius.r8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
    );
  }
}

/// 작은 회색 꼬리표 (예: `24단어`, `암기 완료`) — 높이 22, 반경 2, 좌우 7.
class AppTag extends StatelessWidget {
  const AppTag(this.label, {super.key, this.leading, this.background = AppColors.surfaceDisabled, this.foreground = AppColors.textSecondary});

  final String label;
  final Widget? leading;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s7),
      decoration: BoxDecoration(color: background, borderRadius: AppRadius.all(AppRadius.r2)),
      child: IconTheme.merge(
        data: IconThemeData(color: foreground, size: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s4,
          children: [
            ?leading,
            Text(label, style: AppText.caption12.semiBold.copyWith(color: foreground, height: 1)),
          ],
        ),
      ),
    );
  }
}

/// 얇은 진행 막대 — 높이 4, 반경 2, Gray-05 위 대표색.
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({super.key, required this.value, this.color = AppColors.primary});

  /// 0~1.
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.all(AppRadius.r2),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 4,
        backgroundColor: AppColors.surfaceDisabled,
        color: color,
      ),
    );
  }
}
