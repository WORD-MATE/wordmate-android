import 'package:flutter/material.dart';

import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';

/// Figma `App/Sheets/Confirm`의 뒤 배경: Gray-19 45%.
final sheetBarrierColor = AppColors.overlay.withValues(alpha: 0.45);

/// 화면 아래에서 올라오는 시트. Figma `App/Sheets/*` 공통 모양.
///
/// 위쪽 반경 8, 안쪽 여백 24/20/20/20, 최대 너비 480.
Future<T?> showAppSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    barrierColor: sheetBarrierColor,
    constraints: const BoxConstraints(maxWidth: 480),
    shape: RoundedRectangleBorder(borderRadius: AppRadius.top(AppRadius.r8)),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s24, AppSpacing.s20, AppSpacing.s20),
        child: builder(context),
      ),
    ),
  );
}

/// Figma `App/Sheets/Confirm` — 제목 · 설명(Body 15, 보조문자) · 버튼 두 개.
///
/// 확인하면 `true`, 취소하거나 바깥을 누르면 `false`.
Future<bool> showAppConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final result = await showAppSheet<bool>(
    context,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(title, style: AppText.title20)),
        Gap.h(AppSpacing.s8),
        Text(message, style: AppText.body15.copyWith(color: AppColors.textSecondary)),
        Gap.h(AppSpacing.s24),
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: AppButton(
                label: cancelLabel,
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            Expanded(
              child: AppButton(
                label: confirmLabel,
                variant: destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
