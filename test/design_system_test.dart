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

  testWidgets('테마로 앱을 그릴 수 있다', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildAppTheme(), home: const Scaffold(body: Text('WORD MATE'))));
    expect(find.text('WORD MATE'), findsOneWidget);
    final theme = Theme.of(tester.element(find.text('WORD MATE')));
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
  });
}
