import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/battle/battle_home_screen.dart';
import 'package:wordmate/features/battle/battle_models.dart';
import 'package:wordmate/features/battle/battle_play_screens.dart';
import 'package:wordmate/features/battle/battle_room_screens.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

void main() {
  testWidgets('BattleHomeScreen은 모드 카드로 이동을 알린다', (tester) async {
    var created = 0;
    await tester.pumpWidget(_app(BattleHomeScreen(
      stats: const ViewState.loading(),
      actions: BattleHomeActions(
        onQuickMatch: () {},
        onCreateRoom: () => created++,
        onJoinCode: () {},
        onHistory: () {},
        onOpenHistory: (_) {},
        onPractice: () {},
        onChallenge: () {},
        onNotifications: () {},
      ),
    )));
    await tester.tap(find.text('대결방 만들기'));
    expect(created, 1);
  });

  testWidgets('매칭 시트는 취소하면 false', (tester) async {
    bool? matched;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        body: TextButton(onPressed: () async => matched = await showQuickMatchSheet(context), child: const Text('open')),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('상대를 찾고 있어요'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('3'), findsOneWidget);
    await tester.tap(find.text('매칭 취소'));
    await tester.pumpAndSettle();
    expect(matched, isFalse);
  });

  testWidgets('BattleCreateScreen은 단어팩을 골라야 만들 수 있다', (tester) async {
    BattleRoomSettings? settings;
    Widget build(BattlePackChoice? pack) => _app(BattleCreateScreen(
          pack: pack,
          onBack: () {},
          onPickPack: () {},
          onCreate: (s) => settings = s,
        ));
    await tester.pumpWidget(build(null));
    await tester.tap(find.text('방 만들기'));
    expect(settings, isNull);

    await tester.pumpWidget(build(const BattlePackChoice(id: 'p1', title: '팩', subtitle: '24단어', official: true)));
    await tester.tap(find.text('20문항'));
    await tester.pump();
    await tester.tap(find.text('방 만들기'));
    expect(settings?.packId, 'p1');
    expect(settings?.questionCount, 20);
    expect(settings?.maxPlayers, 8);
  });

  testWidgets('JoinCodeScreen은 6자리를 대문자로 받아 참가한다', (tester) async {
    String? code;
    await tester.pumpWidget(_app(JoinCodeScreen(onBack: () {}, onJoin: (c) => code = c)));
    await tester.enterText(find.byType(TextField), 'k7q2m');
    await tester.pump();
    await tester.tap(find.text('참가하기'));
    expect(code, isNull);
    await tester.enterText(find.byType(TextField), 'k7q2mx');
    await tester.pump();
    await tester.tap(find.text('참가하기'));
    expect(code, 'K7Q2MX');
  });

  testWidgets('BattleLobbyScreen은 방장에게만 시작과 내보내기를 보여 준다', (tester) async {
    BattlePlayer? kicked;
    BattleLobby lobby(bool host) => BattleLobby(
          code: 'K7Q2MX',
          packTitle: '팩',
          questionTypeLabel: '영어 4지선다',
          questionSummary: '10문항 · 문항당 10초',
          maxPlayers: 8,
          amHost: host,
          players: [
            BattlePlayer(userId: 'me', name: '나', isMe: true, isHost: host),
            BattlePlayer(userId: 'u2', name: '친구', isHost: !host),
          ],
        );
    await tester.pumpWidget(_app(BattleLobbyScreen(
      state: ViewState.data(lobby(true)),
      onLeave: () {},
      onCopyCode: () {},
      onShare: () {},
      onKick: (p) => kicked = p,
      onStart: () {},
    )));
    expect(find.text('2명으로 시작하기'), findsOneWidget);
    await tester.tap(find.byTooltip('친구 내보내기'));
    expect(kicked?.userId, 'u2');

    await tester.pumpWidget(_app(BattleLobbyScreen(
      state: ViewState.data(lobby(false)),
      onLeave: () {},
      onCopyCode: () {},
      onShare: () {},
      onKick: (_) {},
      onStart: () {},
    )));
    expect(find.text('방장을 기다리는 중'), findsOneWidget);
    expect(find.byTooltip('친구 내보내기'), findsNothing);
  });

  testWidgets('BattlePlayScreen은 한 번만 고르게 한다', (tester) async {
    final answers = <int>[];
    await tester.pumpWidget(_app(BattlePlayScreen(
      question: const ViewState.data(BattleQuestion(
        number: 2,
        total: 10,
        instruction: '알맞은 영어를 고르세요',
        prompt: '구별하다',
        choices: ['consequence', 'distinguish', 'flexible', 'benefit'],
        secondsLeft: 8,
        timeLimit: 10,
        myRank: 1,
        myScore: 0,
      )),
      onAnswer: answers.add,
      onReact: (_) {},
      onLeave: () {},
    )));
    await tester.tap(find.text('distinguish'));
    await tester.pump();
    await tester.tap(find.text('flexible'));
    expect(answers, [1]);
  });

  testWidgets('BattleResultScreen은 남만 신고할 수 있다', (tester) async {
    BattleRanking? reported;
    await tester.pumpWidget(_app(BattleResultScreen(
      state: const ViewState.data(BattleResult(
        myRank: 1,
        myScore: 1320,
        myCorrect: 9,
        total: 10,
        xpGained: 30,
        rankings: [
          BattleRanking(userId: 'me', rank: 1, name: '나', correctCount: 9, score: 1320, isMe: true),
          BattleRanking(userId: 'u2', rank: 2, name: '친구', correctCount: 8, score: 1210),
        ],
        wrongWords: [BattleWrongWord(term: 'anticipate', meaning: '예상하다')],
      )),
      onClose: () {},
      onShare: () {},
      onReport: (p) => reported = p,
      onWrongWords: () {},
    )));
    expect(find.text('1위! 축하해요'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('신고'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('신고'));
    expect(reported?.userId, 'u2');
  });
}
