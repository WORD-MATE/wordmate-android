import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_selection.dart';
import '../controls/app_text_field.dart';

/// Figma `App/Layout/Section-header` — 섹션 제목(Title 18 Bold)과 오른쪽 "더 보기" 링크.
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({super.key, required this.title, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppText.title18.copyWith(letterSpacing: -0.36)),
          ),
        ),
        if (actionLabel != null)
          InkWell(
            onTap: onAction,
            borderRadius: AppRadius.all(AppRadius.r4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!, style: AppText.body13.semiBold.copyWith(color: AppColors.textTertiary)),
                const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
              ],
            ),
          ),
      ],
    );
  }
}

/// Figma `App/Settings/Toggle-row` — 최소 높이 56, 위아래 8, 아래 테두리.
///
/// 제목 Body 15 SemiBold, 설명 Caption 12 Medium(흐린문자), 오른쪽 [AppSwitch].
class AppToggleRow extends StatelessWidget {
  const AppToggleRow({super.key, required this.title, required this.value, required this.onChanged, this.subtitle});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: AppText.body15.semiBold),
                  if (subtitle != null)
                    Text(subtitle!, style: AppText.caption12.medium.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            AppSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Controls/Form-field` — 라벨 · 입력창 · 도움말, 간격 8.
///
/// 라벨 Body 13 SemiBold(보조문자), 도움말 Caption 12 Regular(흐린문자).
class AppFormField extends StatelessWidget {
  const AppFormField({super.key, required this.label, required this.field, this.helperText});

  final String label;

  /// 보통 [AppTextField] 또는 [AppTextArea].
  final Widget field;

  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s8,
      children: [
        Text(label, style: AppText.body13.semiBold.copyWith(color: AppColors.textSecondary)),
        field,
        if (helperText != null) Text(helperText!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
      ],
    );
  }
}

/// Figma `App/Layout/Bottom-CTA` — 화면 아래 고정 버튼 영역.
///
/// 흰 배경, 위아래 12 · 좌우 20, 버튼 사이 12. [children]은 같은 너비로 나눈다.
class AppBottomCta extends StatelessWidget {
  const AppBottomCta({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20, vertical: AppSpacing.s12),
          child: Row(
            spacing: AppSpacing.s12,
            children: [for (final c in children) Expanded(child: c)],
          ),
        ),
      ),
    );
  }
}
