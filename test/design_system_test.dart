import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

void main() {
  test('역할별 색상은 Figma 값과 같다', () {
    expect(AppColors.background, const Color(0xFFFFFFFF));
    expect(AppColors.surface, const Color(0xFFF8F9FA));
    expect(AppColors.border, const Color(0xFFE5E7EA));
    expect(AppColors.textPrimary, const Color(0xFF121417));
    expect(AppColors.primary, const Color(0xFFB6E02A));
    expect(AppColors.error, const Color(0xFFC13D2C));
  });

  test('반투명 색상은 이름의 불투명도를 따른다', () {
    expect(PaletteAlpha.gray18A40.a, closeTo(0.40, 0.001));
    expect(PaletteAlpha.gray17A3_5.a, closeTo(0.035, 0.001));
  });

  test('타이포 토큰은 Figma 행간·자간을 따르고 굵기만 바꿀 수 있다', () {
    final style = AppText.body15;
    expect(style.fontSize, 15);
    expect(style.fontSize! * style.height!, closeTo(22.5, 0.001));
    expect(style.letterSpacing, -0.15);

    final bold = style.bold;
    expect(bold.fontWeight, FontWeight.w700);
    expect(bold.height, style.height);
  });

  test('Elevation은 Figma blur를 Flutter sigma로 바꿔 넣는다', () {
    final shadow = AppElevation.e04.single;
    expect(shadow.offset, const Offset(0, 14));
    expect(shadow.color.a, closeTo(0.35, 0.001));
    // Figma blur 32 → sigma 16
    expect(shadow.blurSigma, closeTo(16, 0.001));
    expect(AppElevation.e01, isEmpty);
  });

  test('Figma 핸들 변환은 상자 비율과 무관하게 정규화 좌표로 색 위치를 정한다', () {
    const handles = FigmaGradientHandles(Offset(0, 0.27), Offset(1, 0.73));
    for (final bounds in [const Rect.fromLTWH(0, 0, 1172, 62), const Rect.fromLTWH(20, 40, 335, 160)]) {
      final toGradient = Matrix4.inverted(handles.transform(bounds)!);
      // centerLeft→centerRight 그라데이션에서의 위치(0~1)
      double t(double u, double v) {
        final p = MatrixUtils.transformPoint(toGradient, Offset(bounds.left + u * bounds.width, bounds.top + v * bounds.height));
        return (p.dx - bounds.left) / bounds.width;
      }

      expect(t(0, 0.27), closeTo(0, 1e-9));
      expect(t(1, 0.73), closeTo(1, 1e-9));
      expect(t(0.5, 0.5), closeTo(0.5, 1e-9));
    }
  });

  test('Figma 핸들 변환은 세로 방향 핸들도 처리한다', () {
    const handles = FigmaGradientHandles(Offset(0.5, 0), Offset(0.5, 1));
    const bounds = Rect.fromLTWH(10, 20, 335, 160);
    final m = handles.transform(bounds);
    expect(m, isNotNull);
    final toGradient = Matrix4.inverted(m!);
    double t(double u, double v) {
      final p = MatrixUtils.transformPoint(toGradient, Offset(bounds.left + u * bounds.width, bounds.top + v * bounds.height));
      return (p.dx - bounds.left) / bounds.width;
    }

    expect(t(0.5, 0), closeTo(0, 1e-9));
    expect(t(0.5, 1), closeTo(1, 1e-9));
    // 같은 높이면 가로 위치와 상관없이 같은 색
    expect(t(0, 0.3), closeTo(t(1, 0.3), 1e-9));
  });

  testWidgets('테마로 앱을 그릴 수 있다', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(), home: const Scaffold(body: Text('WORD MATE'))));
    expect(find.text('WORD MATE'), findsOneWidget);
    final theme = Theme.of(tester.element(find.text('WORD MATE')));
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });
}
