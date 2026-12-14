import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/common/widgets/highlight_text.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/home/home_models.dart';
import 'package:wordmate/features/home/home_screen.dart';
import 'package:wordmate/features/home/notifications_screen.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

HomeActions _actions({VoidCallback? onBattle, ValueChanged<DailyMission>? onClaim}) => HomeActions(
      onNotifications: () {},
      onStudy: () {},
      onBattle: onBattle ?? () {},
      onReview: () {},
      onWrongNotes: () {},
      onContinueStudy: (_) {},
      onAllPacks: () {},
      onMorningQuiz: () {},
      onClaimMission: onClaim ?? (_) {},
      onRanking: () {},
    );

void main() {
  testWidgets('HomeScreen은 받은 데이터로 구획을 그리고 없는 구획은 숨긴다', (tester) async {
    DailyMission? claimed;
    var battles = 0;
    const mission = DailyMission(id: 'm1', title: '대결 1회 참여', progress: 1, target: 1, rewardXp: 15, status: MissionStatus.claimable);
    await tester.pumpWidget(_app(HomeScreen(
      state: const ViewState.data(HomeData(
        userName: '테스트',
        todayXp: 0,
        dailyXpGoal: 500,
        reviewDueCount: 3,
        wrongNoteCount: 0,
        missions: [mission],
      )),
      actions: _actions(onBattle: () => battles++, onClaim: (m) => claimed = m),
    )));

    expect(find.text('테스트님, 오늘도\n단어 10개만 해볼까요?'), findsOneWidget);
    expect(find.text('오늘 할 일'), findsOneWidget);
    expect(find.text('이어서 학습'), findsNothing);

    await tester.tap(find.text('대결하기'));
    expect(battles, 1);

    await tester.scrollUntilVisible(find.text('+15 XP 받기'), 200);
    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.tap(find.text('+15 XP 받기'));
    expect(claimed, mission);
  });

  testWidgets('HomeScreen은 불러오는 중이면 로딩을 보여 준다', (tester) async {
    await tester.pumpWidget(_app(HomeScreen(state: const ViewState.loading(), actions: _actions())));
    expect(find.bySemanticsLabel('불러오는 중'), findsOneWidget);
  });

  test('underlineKeywords는 핵심어만 밑줄 긋는다', () {
    final spans = underlineKeywords('Small habits, repeated', ['habits']);
    expect(spans.map((s) => s.text), ['Small ', 'habits', ', repeated']);
    expect(spans[1].style?.decoration, TextDecoration.underline);
  });

  testWidgets('NotificationsScreen은 빈 목록 안내와 모두 읽음을 보여 준다', (tester) async {
    await tester.pumpWidget(_app(NotificationsScreen(
      state: const ViewState.data([]),
      onBack: () {},
      onOpen: (_) {},
      onReadAll: () {},
      onSettings: () {},
    )));
    expect(find.text('새 알림이 없어요'), findsOneWidget);
    expect(find.text('모두 읽음'), findsNothing);

    NotificationEntry? opened;
    const entry = NotificationEntry(
      id: 'n1',
      kind: NotificationKind.friend,
      title: '친구 요청',
      body: '친구 요청을 보냈어요.',
      timeLabel: '2시간 전',
      read: false,
    );
    await tester.pumpWidget(_app(NotificationsScreen(
      state: const ViewState.data([entry]),
      onBack: () {},
      onOpen: (n) => opened = n,
      onReadAll: () {},
      onSettings: () {},
    )));
    expect(find.text('모두 읽음'), findsOneWidget);
    await tester.tap(find.text('친구 요청'));
    expect(opened, entry);
  });
}
