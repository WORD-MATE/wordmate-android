import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

Widget _app(Widget child, {PreferredSizeWidget? appBar, Widget? bottom}) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(appBar: appBar, body: child, bottomNavigationBar: bottom),
    );

void main() {
  testWidgets('AppTabBar는 높이 64이고 누른 탭 번호를 알려 준다', (tester) async {
    int? tapped;
    await tester.pumpWidget(_app(
      const SizedBox(),
      bottom: AppTabBar(items: AppTabBar.defaultItems, currentIndex: 0, onTap: (i) => tapped = i),
    ));
    expect(tester.getSize(find.byType(AppTabBar)).height, 64);
    await tester.tap(find.text('랭킹'));
    expect(tapped, 3);

    final home = tester.widget<Text>(find.text('홈'));
    final my = tester.widget<Text>(find.text('마이'));
    expect(home.style!.color, AppColors.textPrimary);
    expect(my.style!.color, AppColors.textTertiary);
  });

  testWidgets('AppTopBar.back은 제목과 뒤로 버튼을 보여 준다', (tester) async {
    var back = 0;
    await tester.pumpWidget(_app(
      const SizedBox(),
      appBar: AppTopBar.back(
        title: '단어 추가',
        onBack: () => back++,
        actions: [AppIconButton(icon: AppIcons.notification, tooltip: '알림', badgeCount: 2, onPressed: () {})],
      ),
    ));
    expect(find.text('단어 추가'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('뒤로'));
    expect(back, 1);
  });

  testWidgets('AppTopBar.home은 워드마크를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(const SizedBox(), appBar: const AppTopBar.home()));
    expect(find.byType(BrandLockup), findsOneWidget);
  });

  testWidgets('AppStudyProgressBar는 진행률과 카운터를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(const SizedBox(), appBar: AppStudyProgressBar(current: 3, total: 10, onPause: () {})));
    expect(find.text('3/10'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, closeTo(0.3, 1e-9));
  });

  testWidgets('AppSegmentedTab과 AppFilterChip은 선택을 바꾼다', (tester) async {
    var seg = 0;
    var chip = '전체';
    await tester.pumpWidget(_app(StatefulBuilder(
      builder: (context, setState) => Column(children: [
        AppSegmentedTab(
          labels: const ['영어 보고 뜻 맞히기', '뜻 보고 영어 맞히기'],
          selectedIndex: seg,
          onChanged: (i) => setState(() => seg = i),
        ),
        AppFilterChipBar(children: [
          for (final (label, count) in [('전체', 24), ('새 단어', 9)])
            AppFilterChip(label: label, count: count, selected: chip == label, onTap: () => setState(() => chip = label)),
        ]),
      ]),
    )));
    await tester.tap(find.text('뜻 보고 영어 맞히기'));
    await tester.tap(find.text('새 단어'));
    await tester.pumpAndSettle();
    expect(seg, 1);
    expect(chip, '새 단어');
    expect(tester.getSize(find.widgetWithText(AppFilterChip, '새 단어')).height, 34);
  });

  testWidgets('AppToggleRow는 스위치로 값을 바꾼다', (tester) async {
    bool? value;
    await tester.pumpWidget(_app(AppToggleRow(
      title: '학습 리마인더',
      subtitle: '정한 시간에 오늘 학습을 알려 줘요',
      value: false,
      onChanged: (v) => value = v,
    )));
    await tester.tap(find.byType(AppSwitch));
    expect(value, isTrue);
  });

  testWidgets('AppSectionHeader와 AppFormField를 그린다', (tester) async {
    var more = 0;
    await tester.pumpWidget(_app(Column(children: [
      AppSectionHeader(title: '이어서 학습', actionLabel: '전체 단어팩', onAction: () => more++),
      const AppFormField(label: '뜻', field: AppTextField(hintText: '버리다, 포기하다'), helperText: '최대 5개'),
    ])));
    await tester.tap(find.text('전체 단어팩'));
    expect(more, 1);
    expect(find.text('최대 5개'), findsOneWidget);
  });

  testWidgets('showAppConfirmSheet는 누른 버튼에 따라 결과를 돌려준다', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(_app(Builder(builder: (c) {
      ctx = c;
      return const SizedBox();
    })));

    Future<bool> open() => showAppConfirmSheet(
          ctx,
          title: '학습을 멈출까요?',
          message: '지금까지 푼 문항은 저장돼요.',
          confirmLabel: '그만하기',
          cancelLabel: '이어하기',
        );

    var result = open();
    await tester.pumpAndSettle();
    await tester.tap(find.text('그만하기'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);

    result = open();
    await tester.pumpAndSettle();
    await tester.tap(find.text('이어하기'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('AppBottomCta는 버튼을 같은 너비로 나눈다', (tester) async {
    await tester.pumpWidget(_app(
      const SizedBox(),
      bottom: AppBottomCta(children: [
        AppButton(key: const Key('a'), label: '단어 추가', variant: AppButtonVariant.secondary, expanded: true, onPressed: () {}),
        AppButton(key: const Key('b'), label: '학습 시작', expanded: true, onPressed: () {}),
      ]),
    ));
    expect(tester.getSize(find.byKey(const Key('a'))).width, tester.getSize(find.byKey(const Key('b'))).width);
  });
}
