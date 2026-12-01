import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

void main() {
  testWidgets('AppIcon은 Figma 기본 크기로 그리고 크기를 바꿀 수 있다', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Row(children: [AppIcon(AppIcons.volume), AppIcon(AppIcons.volume, size: 20)]),
    ));
    final icons = tester.widgetList<Icon>(find.byType(Icon)).toList();
    expect(icons[0].size, 18);
    expect(icons[1].size, 20);
  });

  testWidgets('BrandLockup은 지정한 높이로 그려진다', (tester) async {
    await tester.pumpWidget(const Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: BrandLockup()),
    ));
    expect(tester.getSize(find.byType(BrandLockup)).height, 26);
    expect(find.bySemanticsLabel('WORD MATE'), findsOneWidget);
  });
}
