import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

InputDecoration _decoration({required String? hint, required TextStyle hintStyle, Widget? prefix, EdgeInsets? padding}) {
  final border = OutlineInputBorder(borderRadius: AppRadius.all(AppRadius.r6), borderSide: BorderSide.none);
  return InputDecoration(
    hintText: hint,
    hintStyle: hintStyle,
    filled: true,
    fillColor: AppColors.surfaceSubtle,
    isDense: true,
    contentPadding: padding,
    prefixIcon: prefix,
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    border: border,
    enabledBorder: border,
    disabledBorder: border,
    focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.borderInput)),
    errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.error)),
    focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.error)),
  );
}

/// Figma `Wordmate/Controls/Text-input` — 높이 50, 보조배경, 반경 6, 좌우 14.
///
/// [leadingIcon]을 주면 검색창처럼 앞에 아이콘이 붙는다(아이콘과 글자 사이 12).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.leadingIcon,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.autofocus = false,
    this.enabled = true,
    this.maxLength,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String? hintText;
  final AppIconData? leadingIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool autofocus;
  final bool enabled;
  final int? maxLength;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final textStyle = AppText.body15.copyWith(letterSpacing: 0, height: 1);
    return SizedBox(
      height: 50,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofocus: autofocus,
        enabled: enabled,
        maxLength: maxLength,
        style: textStyle,
        cursorColor: AppColors.textPrimary,
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        decoration: _decoration(
          hint: hintText,
          hintStyle: textStyle.copyWith(color: AppColors.textTertiary),
          padding: EdgeInsets.only(left: leadingIcon == null ? AppSpacing.s14 : 0, right: AppSpacing.s14),
          prefix: leadingIcon == null
              ? null
              : Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.s14, right: AppSpacing.s12),
                  child: AppIcon(leadingIcon!, color: AppColors.textTertiary),
                ),
        ).copyWith(counterText: ''),
      ),
    );
  }
}

/// Figma `Wordmate/Controls/Text-area` — 최소 높이 80, 안쪽 여백 14, Body 15 (행간 25.5).
class AppTextArea extends StatelessWidget {
  const AppTextArea({
    super.key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.minLines = 3,
    this.maxLines = 6,
    this.maxLength,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textStyle = AppText.body15.copyWith(letterSpacing: 0, height: 25.5 / 15);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        minLines: minLines,
        maxLines: maxLines,
        maxLength: maxLength,
        enabled: enabled,
        style: textStyle,
        cursorColor: AppColors.textPrimary,
        keyboardType: TextInputType.multiline,
        decoration: _decoration(
          hint: hintText,
          hintStyle: textStyle.copyWith(color: AppColors.textTertiary),
          padding: const EdgeInsets.all(AppSpacing.s14),
        ),
      ),
    );
  }
}

/// Figma `App/Controls/Search-input` — 목록 위의 작은 검색창.
///
/// 높이 40 · 반경 4 · 보조배경 · 돋보기 16 · Body 13. 큰 검색창은 [AppTextField]에
/// `leadingIcon: AppIcons.search`를 준다.
class AppSearchInput extends StatelessWidget {
  const AppSearchInput({super.key, this.controller, this.hintText, this.onChanged, this.onSubmitted, this.focusNode});

  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final textStyle = AppText.body13.copyWith(letterSpacing: 0, height: 1);
    final decoration = _decoration(
      hint: hintText,
      hintStyle: textStyle.copyWith(color: AppColors.textTertiary),
      padding: const EdgeInsets.only(right: AppSpacing.s12),
      prefix: const Padding(
        padding: EdgeInsets.only(left: AppSpacing.s12, right: AppSpacing.s8),
        child: AppIcon(AppIcons.search, size: 16, color: AppColors.textTertiary),
      ),
    );
    final radius = OutlineInputBorder(borderRadius: AppRadius.all(AppRadius.r4), borderSide: BorderSide.none);
    return SizedBox(
      height: 40,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        style: textStyle,
        cursorColor: AppColors.textPrimary,
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        decoration: decoration.copyWith(
          border: radius,
          enabledBorder: radius,
          disabledBorder: radius,
          focusedBorder: radius.copyWith(borderSide: const BorderSide(color: AppColors.borderInput)),
        ),
      ),
    );
  }
}
