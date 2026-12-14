import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/social/friends_screen.dart';
import 'package:wordmate/features/social/rewards_screens.dart';
import 'package:wordmate/features/social/social_models.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _a = FriendUser(userId: 'a', name: '가', subtitle: '2학년 2반');
const _b = FriendUser(userId: 'b', name: '나', subtitle: '2학년 2반 · 2시간 전 요청');

void main() {
  testWidgets('FriendsScreen은 탭별 줄과 버튼을 보여 준다', (tester) async {
    FriendUser? accepted;
    await tester.pumpWidget(_app(FriendsScreen(
      state: const ViewState.data(FriendsData(friends: [_a], received: [_b], sent: [], blocked: [])),
      actions: FriendsActions(
        onBack: () {},
        onSearch: (_) {},
        onOpenProfile: (_) {},
        onManage: (_) {},
        onAccept: (u) => accepted = u,
        onDecline: (_) {},
        onCancel: (_) {},
        onUnblock: (_) {},
        onRequest: (_) {},
      ),
    )));
    expect(find.text('가'), findsOneWidget);
    await tester.tap(find.text('받은 요청 1'));
    await tester.pump();
    await tester.tap(find.text('수락'));
    expect(accepted, _b);
    await tester.tap(find.text('보낸 요청 0'));
    await tester.pump();
    expect(find.text('보낸 친구 요청이 없어요'), findsOneWidget);
  });

  testWidgets('차단한 사용자의 프로필은 업적을 숨기고 차단 해제를 보여 준다', (tester) async {
    await tester.pumpWidget(_app(ProfileScreen(
      state: const ViewState.data(UserProfile(userId: 'a', name: '안율', subtitle: '1학년 4반', relation: FriendRelation.blocked, achievements: ['첫걸음'])),
      onBack: () {},
      onFriendAction: (_) {},
      onBlock: (_) {},
      onUnblock: (_) {},
      onReport: (_) {},
    )));
    expect(find.text('차단 해제'), findsOneWidget);
    expect(find.text('첫걸음'), findsNothing);
  });

  testWidgets('XpHistoryScreen은 출처로 거르고 하루 합계를 다시 낸다', (tester) async {
    await tester.pumpWidget(_app(XpHistoryScreen(
      state: const ViewState.data(XpHistoryData(totalXp: 2340, todayXp: 49, dailyCap: 500, days: [
        XpDay(dateLabel: '오늘 · 11월 8일', entries: [
          XpEntry(title: '팩 학습', subtitle: '학습', xp: 34, source: XpSource.study),
          XpEntry(title: '미션 완료', subtitle: '미션', xp: 15, source: XpSource.mission),
        ]),
      ])),
      onBack: () {},
    )));
    expect(find.text('2,340'), findsOneWidget);
    expect(find.text('미션 완료'), findsOneWidget);
    await tester.tap(find.text('학습').first);
    await tester.pump();
    expect(find.text('미션 완료'), findsNothing);
  });

  testWidgets('AchievementsScreen은 달성 수를 센다', (tester) async {
    await tester.pumpWidget(_app(AchievementsScreen(
      state: const ViewState.data([
        Achievement(id: '1', title: '첫걸음', description: '첫 학습', category: '학습', current: 1, goal: 1),
        Achievement(id: '2', title: '대결 10승', description: '1위 10번', category: '대결', current: 3, goal: 10),
      ]),
      onBack: () {},
    )));
    expect(find.textContaining('대결 10승', findRichText: true), findsOneWidget);
  });
}
