import 'package:flutter/painting.dart';

import 'colors.dart';

/// Figma "Wordmate / 02 · Typography".
///
/// Figma에는 화면에서 실제로 쓰인 조합이 99개 스타일로 정리되어 있다. 같은 크기의
/// 스타일은 굵기만 다르고 행간·자간이 같으므로, 여기서는 **크기별 토큰 하나**에
/// 시안에서 가장 많이 쓰인 굵기를 기본으로 두고 [AppTextWeight] 확장으로 굵기를 바꾼다.
///
/// ```dart
/// Text('단어팩', style: AppText.title18);          // Bold
/// Text('단어팩', style: AppText.title18.extraBold); // ExtraBold
/// ```
abstract final class AppText {
  /// 시안 폰트. 파일은 assets/fonts, 굵기 400~900을 pubspec.yaml에 등록했다.
  static const fontFamily = 'Pretendard';

  /// 본문 계열 기본 자간(px).
  static const _ls = -0.15;

  static TextStyle _style(double size, double lineHeight, FontWeight weight, double letterSpacing) => TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: AppColors.textPrimary,
        leadingDistribution: TextLeadingDistribution.even,
      );

  // Display — 브랜드·점수처럼 화면에 한두 번 쓰는 큰 숫자/문자
  static final display176 = _style(176, 176, FontWeight.w800, -8.8);
  static final display96 = _style(96, 96, FontWeight.w800, -0.75);
  static final display48 = _style(48, 55.2, FontWeight.w800, -1.68);

  // Heading
  static final heading44 = _style(44, 44, FontWeight.w800, -1.76);
  static final heading42 = _style(42, 53.76, FontWeight.w800, -1.68);
  static final heading40 = _style(40, 60, FontWeight.w800, -1.2);
  static final heading36 = _style(36, 46.8, FontWeight.w800, -1.26);
  static final heading32 = _style(32, 43.2, FontWeight.w800, -0.96);
  static final heading28 = _style(28, 42, FontWeight.w800, -0.84);
  static final heading26 = _style(26, 36.4, FontWeight.w800, -0.52);
  static final heading24 = _style(24, 36, FontWeight.w800, -0.72);

  // Title
  static final title22 = _style(22, 33, FontWeight.w800, -0.66);
  static final title20 = _style(20, 30, FontWeight.w700, _ls);
  static final title19 = _style(19, 28.5, FontWeight.w800, _ls);
  static final title18 = _style(18, 27, FontWeight.w700, _ls);
  static final title17 = _style(17, 25.5, FontWeight.w700, _ls);
  static final title16 = _style(16, 24, FontWeight.w700, _ls);

  // Body
  static final body15 = _style(15, 22.5, FontWeight.w400, _ls);
  static final body14 = _style(14, 21, FontWeight.w400, _ls);
  static final body13 = _style(13, 19.5, FontWeight.w400, _ls);

  // Caption
  static final caption12 = _style(12, 18, FontWeight.w400, _ls);
  static final caption11 = _style(11, 16.5, FontWeight.w400, _ls);
}

/// Figma 스타일 이름의 굵기(Regular~Black)로 바꾸는 확장.
extension AppTextWeight on TextStyle {
  TextStyle get regular => copyWith(fontWeight: FontWeight.w400);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get bold => copyWith(fontWeight: FontWeight.w700);
  TextStyle get extraBold => copyWith(fontWeight: FontWeight.w800);
  TextStyle get black => copyWith(fontWeight: FontWeight.w900);
}
