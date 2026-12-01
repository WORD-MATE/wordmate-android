import 'package:flutter/material.dart';

import 'tokens/colors.dart';
import 'tokens/spacing.dart';
import 'tokens/typography.dart';

/// 디자인 토큰으로 만든 앱 전체 [ThemeData].
ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: AppText.fontFamily,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      secondary: AppColors.info,
      onSecondary: Palette.gray01,
      error: AppColors.error,
      onError: Palette.gray01,
      surface: AppColors.background,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      surfaceContainerLowest: AppColors.background,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: AppColors.surfaceSubtle,
      outline: AppColors.borderInput,
      outlineVariant: AppColors.border,
      scrim: AppColors.overlay,
      shadow: Palette.gray20,
    ),
    scaffoldBackgroundColor: AppColors.background,
    dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
    textTheme: TextTheme(
      displayLarge: AppText.display96,
      displayMedium: AppText.display48,
      displaySmall: AppText.heading36,
      headlineLarge: AppText.heading32,
      headlineMedium: AppText.heading28,
      headlineSmall: AppText.heading24,
      titleLarge: AppText.title22,
      titleMedium: AppText.title18,
      titleSmall: AppText.title16,
      bodyLarge: AppText.body15,
      bodyMedium: AppText.body14,
      bodySmall: AppText.body13,
      labelLarge: AppText.body14.semiBold,
      labelMedium: AppText.caption12.semiBold,
      labelSmall: AppText.caption11.medium,
    ),
    splashFactory: InkRipple.splashFactory,
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      modalBarrierColor: PaletteAlpha.gray18A40,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.top(AppRadius.r12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      barrierColor: PaletteAlpha.gray18A40,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.all(AppRadius.r12)),
    ),
  );
}
