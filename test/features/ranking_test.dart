import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/ranking/ranking_screens.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  testWidgets('RankingScreen은 시상대·목록·내 순위를 그리고 탭을 알린다', (tester) async {
    final queries = <(String, RankingPeriod)>[];
    await tester.pumpWidget(_app(RankingScreen(
      scopes: const [RankingScope(id: 'SCHOOL', label: '학교 전체'), RankingScope(id: 'FRIENDS', label: '친구')],
      state: const ViewState.data(RankingData(
        entries: [
          RankingEntry(userId: 'a', rank: 1, name: '일등', xp: 1840),
          RankingEntry(userId: 'b', rank: 2, name: '이등', xp: 1732),
          RankingEntry(userId: 'c', rank: 4, name: '사등', xp: 1549, rankChange: 3),
        ],
        me: RankingEntry(userId: 'me', rank: 23, name: '나', xp: 412, isMe: true),
      )),
      onQueryChanged: (s, p) => queries.add((s.id, p)),
      onOpenUser: (_) {},
      onNotifications: () {},
    )));
    expect(find.text('일등'), findsOneWidget);
    expect(find.text('사등'), findsOneWidget);
    expect(find.text('23'), findsOneWidget);

    await tester.tap(find.text('친구'));
    await tester.tap(find.text('월간'));
    expect(queries, [('FRIENDS', RankingPeriod.weekly), ('FRIENDS', RankingPeriod.monthly)]);
  });

  testWidgets('BadgesScreen은 달별로 묶고 주간만 거른다', (tester) async {
    BadgeEntry? chosen;
    const weekly = BadgeEntry(
      id: 'b1',
      medal: AppMedal.top10,
      title: '10월 5주차 주간 상위 10%',
      subtitle: '최종 28위',
      monthLabel: '2026년 11월',
      weekly: true,
    );
    await tester.pumpWidget(_app(BadgesScreen(
      state: const ViewState.data([
        weekly,
        BadgeEntry(id: 'b2', medal: AppMedal.gold, title: '9월 월간 금', subtitle: '최종 1위', monthLabel: '2026년 10월', weekly: false),
      ]),
      onBack: () {},
      onSetRepresentative: (b) => chosen = b,
    )));
    expect(find.text('2026년 10월'), findsOneWidget);
    await tester.tap(find.text('주간'));
    await tester.pump();
    expect(find.text('2026년 10월'), findsNothing);
    await tester.tap(find.text('10월 5주차 주간 상위 10%'));
    expect(chosen, weekly);
  });
}
