import 'package:flutter/painting.dart';

/// Figma "Wordmate / Elevation" 효과 스타일.
///
/// 값은 디자인 시스템 페이지의 시안 캡처를 픽셀 단위로 맞춰서 얻었다(오차 약 1.4/255).
/// Figma의 blur는 CSS와 같이 sigma = blur / 2 이지만 Flutter의 [BoxShadow.blurRadius]는
/// sigma = r × 0.57735 + 0.5 이므로, [_figma]에서 Figma 값을 그대로 넣으면 변환한다.
///
/// ```dart
/// Container(decoration: BoxDecoration(color: Colors.white, boxShadow: AppElevation.e04));
/// ```
abstract final class AppElevation {
  /// 01 · 흰 배경 시안에서는 그림자가 보이지 않는다(값 미확인).
  static const List<BoxShadow> e01 = [];

  /// 02 · 흰 배경 시안에서는 그림자가 보이지 않는다(값 미확인).
  static const List<BoxShadow> e02 = [];

  /// 03 · 옅고 넓은 그림자. Figma: 0 14 32 / 12%
  static final e03 = [_figma(y: 14, blur: 32, alpha: 0.12)];

  /// 04 · 진하고 넓은 그림자. Figma: 0 14 32 / 35%
  static final e04 = [_figma(y: 14, blur: 32, alpha: 0.35)];

  /// 05 · 바닥에 붙은 얇은 그림자. Figma: 0 1 2 / 12%
  static final e05 = [_figma(y: 1, blur: 2, alpha: 0.12)];

  /// 06 · 진한 그림자. Figma: 0 10 24 / 35%
  static final e06 = [_figma(y: 10, blur: 24, alpha: 0.35)];

  /// Figma 그림자 값(X, Y, Blur, Spread, 불투명도)을 Flutter [BoxShadow]로 바꾼다.
  static BoxShadow _figma({double x = 0, required double y, required double blur, double spread = 0, required double alpha}) {
    final sigma = blur / 2;
    return BoxShadow(
      color: Color.fromRGBO(0, 0, 0, alpha),
      offset: Offset(x, y),
      blurRadius: sigma <= 0.5 ? 0 : (sigma - 0.5) / 0.57735,
      spreadRadius: spread,
    );
  }
}
