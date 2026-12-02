import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// 카드 배경에 [MenuRow]를 묶은 목록. Figma 마이페이지·설정·계정 화면의 메뉴 묶음.
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.all(AppRadius.r8)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: AppSpacing.s16, endIndent: AppSpacing.s16),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 메뉴 한 줄 — 아이콘 · 제목(+설명) · 오른쪽 값 · 꺾쇠 또는 [trailing].
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.title,
    this.icon,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final AppIconData? icon;
  final String title;
  final String? subtitle;

  /// 오른쪽 흐린 글씨. 예: `받은 요청 2`, `2대`.
  final String? value;

  /// 꺾쇠 대신 넣을 위젯 (스위치, 세그먼트 등).
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.textPrimary;
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                if (icon != null) AppIcon(icon!, size: 18, color: destructive ? AppColors.error : AppColors.textSecondary),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppText.body14.bold.copyWith(color: color)),
                      if (subtitle != null)
                        Text(subtitle!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                if (value != null) Text(value!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
