import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/my/my_models.dart';
import 'package:wordmate/features/my/settings_screens.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  testWidgets('NotificationSettingsScreen은 리마인더를 켜야 시간·요일을 보여 준다', (tester) async {
    NotificationSettings? changed;
    Widget build(Set<NotificationCategory> on) => _app(NotificationSettingsScreen(
          state: ViewState.data(NotificationSettings(enabled: on, reminderTime: const TimeOfDayValue(20, 0), reminderDays: const {1})),
          onBack: () {},
          onChanged: (s) => changed = s,
        ));
    await tester.pumpWidget(build({}));
    expect(find.text('알림 시간'), findsNothing);
    await tester.pumpWidget(build({NotificationCategory.studyReminder}));
    expect(find.text('오후 08:00'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('화요일'));
    expect(changed?.reminderDays, {1, 2});
  });

  testWidgets('DevicesScreen은 이 기기를 빼고 로그아웃 버튼을 준다', (tester) async {
    DeviceSession? out;
    await tester.pumpWidget(_app(DevicesScreen(
      state: const ViewState.data([
        DeviceSession(id: 'a', name: 'Windows · Chrome', detail: '웹', current: true, desktop: true),
        DeviceSession(id: 'b', name: 'iPhone', detail: 'iOS', current: false, desktop: false),
      ]),
      onBack: () {},
      onLogoutDevice: (d) => out = d,
      onLogoutOthers: () {},
    )));
    expect(find.text('로그아웃'), findsOneWidget);
    await tester.tap(find.text('로그아웃'));
    expect(out?.id, 'b');
  });
}
