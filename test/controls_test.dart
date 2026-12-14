import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: Scaffold(body: Center(child: child)));

Color? _materialColor(WidgetTester tester, Finder within) =>
    tester.widget<Material>(find.descendant(of: within, matching: find.byType(Material)).first).color;

void main() {
  group('AppButton', () {
    testWidgets('Large는 높이 48, Small은 높이 36·최소 너비 96', (tester) async {
      await tester.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
        AppButton(key: const Key('l'), label: '10문항 시작하기', onPressed: () {}),
        AppButton(key: const Key('s'), label: '확인', size: AppButtonSize.small, onPressed: () {}),
      ])));
      expect(tester.getSize(find.byKey(const Key('l'))).height, 48);
      final small = tester.getSize(find.byKey(const Key('s')));
      expect(small.height, 36);
      expect(small.width, greaterThanOrEqualTo(96));
    });

    testWidgets('누르면 onPressed가 불린다', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_app(AppButton(label: '만들기', onPressed: () => taps++)));
      await tester.tap(find.text('만들기'));
      expect(taps, 1);
    });

    testWidgets('onPressed가 null이면 Muted 색으로 비활성', (tester) async {
      await tester.pumpWidget(_app(const AppButton(key: Key('b'), label: '만들기', onPressed: null)));
      expect(_materialColor(tester, find.byKey(const Key('b'))), AppColors.surfaceDisabled);
    });

    testWidgets('비활성 Danger는 색을 유지하고 불투명도 35%', (tester) async {
      await tester.pumpWidget(_app(const AppButton(
        key: Key('b'),
        label: '신고하기',
        variant: AppButtonVariant.danger,
        onPressed: null,
      )));
      expect(_materialColor(tester, find.byKey(const Key('b'))), AppColors.error);
      expect(tester.widget<Opacity>(find.byType(Opacity)).opacity, 0.35);
    });
  });

  testWidgets('AppIconButton은 40×40이고 알림 개수를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(AppIconButton(
      icon: AppIcons.notification,
      tooltip: '알림',
      badgeCount: 2,
      onPressed: () {},
    )));
    expect(tester.getSize(find.byType(AppIconButton)), const Size(40, 40));
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('AppCheckbox와 AppSwitch는 눌러서 값을 바꾼다', (tester) async {
    var checked = false;
    var on = false;
    await tester.pumpWidget(_app(StatefulBuilder(
      builder: (context, setState) => Column(mainAxisSize: MainAxisSize.min, children: [
        AppCheckbox(value: checked, onChanged: (v) => setState(() => checked = v)),
        AppSwitch(value: on, onChanged: (v) => setState(() => on = v)),
      ]),
    )));
    expect(tester.getSize(find.byType(AppSwitch)), const Size(44, 26));

    await tester.tap(find.byType(AppCheckbox));
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(checked, isTrue);
    expect(on, isTrue);
    expect(find.byIcon(AppIcons.check.icon), findsOneWidget);
  });

  testWidgets('AppRadioTile은 선택한 값을 알려 준다', (tester) async {
    String? picked;
    await tester.pumpWidget(_app(Column(mainAxisSize: MainAxisSize.min, children: [
      for (final r in ['욕설', '기타'])
        AppRadioTile<String>(value: r, groupValue: picked, label: r, onChanged: (v) => picked = v),
    ])));
    await tester.tap(find.text('기타'));
    expect(picked, '기타');
  });

  testWidgets('AppTextField는 높이 50이고 입력을 받는다', (tester) async {
    String? text;
    await tester.pumpWidget(_app(AppTextField(
      hintText: '단어나 뜻으로 찾기',
      leadingIcon: AppIcons.search,
      onChanged: (v) => text = v,
    )));
    expect(tester.getSize(find.byType(AppTextField)).height, 50);
    expect(find.text('단어나 뜻으로 찾기'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'abandon');
    expect(text, 'abandon');
  });

  testWidgets('AppTextArea는 최소 높이 80', (tester) async {
    await tester.pumpWidget(_app(const SizedBox(width: 300, child: AppTextArea(hintText: '자세한 내용 (선택)'))));
    expect(tester.getSize(find.byType(AppTextArea)).height, greaterThanOrEqualTo(80));
  });
}
