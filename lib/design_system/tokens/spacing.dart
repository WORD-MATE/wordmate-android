import 'package:flutter/widgets.dart';

/// Figma "Wordmate / 03 · Spacing & Radius" — Spacing.
///
/// 화면에서 확인된 간격만 수록한다. 숫자는 px(=dp) 값 그대로다.
abstract final class AppSpacing {
  static const s1 = 1.0;
  static const s2 = 2.0;
  static const s3 = 3.0;
  static const s4 = 4.0;
  static const s5 = 5.0;
  static const s6 = 6.0;
  static const s7 = 7.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;
  static const s18 = 18.0;
  static const s19 = 19.0;
  static const s20 = 20.0;
  static const s22 = 22.0;
  static const s23 = 23.0;
  static const s24 = 24.0;
  static const s26 = 26.0;
  static const s28 = 28.0;
  static const s32 = 32.0;
  static const s36 = 36.0;
  static const s40 = 40.0;
  static const s42 = 42.0;
  static const s44 = 44.0;
  static const s48 = 48.0;
  static const s56 = 56.0;
  static const s72 = 72.0;
  static const s96 = 96.0;
}

/// 위젯 사이 빈 공간. `Gap.h(AppSpacing.s12)`처럼 쓴다.
abstract final class Gap {
  static SizedBox h(double height) => SizedBox(height: height);
  static SizedBox w(double width) => SizedBox(width: width);
}

/// Figma "Wordmate / 03 · Spacing & Radius" — Corner radius.
abstract final class AppRadius {
  static const r2 = 2.0;
  static const r3 = 3.0;
  static const r4 = 4.0;
  static const r6 = 6.0;
  static const r8 = 8.0;
  static const r10 = 10.0;
  static const r11 = 11.0;
  static const r12 = 12.0;
  static const r13 = 13.0;
  static const r48 = 48.0;

  /// 모든 모서리가 같은 [BorderRadius].
  static BorderRadius all(double radius) => BorderRadius.all(Radius.circular(radius));

  /// 위쪽 모서리만 둥근 [BorderRadius] (바텀시트 등).
  static BorderRadius top(double radius) => BorderRadius.vertical(top: Radius.circular(radius));
}
