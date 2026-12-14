import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/design_system/design_system.dart';

Widget _app(Widget child) => MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child)),
    );

void main() {
  group('학습', () {
    testWidgets('AppFeedbackPanel은 문구·예문 아래 다음 버튼을 가로로 채운다', (tester) async {
      var next = 0;
      await tester.pumpWidget(_app(AppFeedbackPanel(
        correct: false,
        message: '아쉬워요, 오답노트에 담았어요',
        detail: 'Can you distinguish the twins?',
        onNext: () => next++,
      )));
      expect(find.text('Can you distinguish the twins?'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^틀림')), findsOneWidget);
      expect(tester.getSize(find.byType(AppButton)).width, tester.getSize(find.byType(AppFeedbackPanel)).width);
      await tester.tap(find.text('다음'));
      expect(next, 1);
    });

    testWidgets('AppKnowButtons와 AppExplanation', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(_app(Column(children: [
        AppKnowButtons(onUnknown: () => taps.add('몰라요'), onKnown: () => taps.add('알아요')),
        const AppExplanation(title: '오답이에요', body: '여기서 shape는 동사예요.'),
      ])));
      await tester.tap(find.text('몰라요'));
      await tester.tap(find.text('알아요'));
      expect(taps, ['몰라요', '알아요']);
      expect(find.text('오답이에요'), findsOneWidget);
    });
  });

  group('대결', () {
    testWidgets('AppPackOption은 선택 상태를 알리고 누르면 고른다', (tester) async {
      var picked = 0;
      await tester.pumpWidget(_app(Column(children: [
        AppPackOption(title: '중간고사 대비', subtitle: '내 단어팩 · 18단어', selected: false, onTap: () => picked++),
        AppPackOption(title: '수능 필수 영단어 Day 12', selected: true, onTap: () {}),
      ])));
      expect(find.byIcon(AppIcons.check.icon), findsOneWidget);
      await tester.tap(find.text('중간고사 대비'));
      expect(picked, 1);
    });

    testWidgets('AppInvitePanel은 코드를 한 칸씩 보여 주고 복사·공유를 부른다', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(_app(AppInvitePanel(
        code: '090328',
        onCopy: () => taps.add('copy'),
        onShare: () => taps.add('share'),
        details: const [('단어팩', '수능 필수 영단어 Day 12'), ('문항', '10문항 · 문항당 10초')],
      )));
      expect(find.text('0'), findsNWidgets(2));
      expect(find.text('10문항 · 문항당 10초'), findsOneWidget);
      await tester.tap(find.text('코드 복사'));
      await tester.tap(find.text('링크 공유'));
      expect(taps, ['copy', 'share']);
    });

    testWidgets('AppBattleSeat는 빈자리와 나를 구분한다', (tester) async {
      await tester.pumpWidget(_app(const Row(children: [
        Expanded(child: AppBattleSeat()),
        Expanded(child: AppBattleSeat(name: '한국', subtitle: '2학년 2반 · 실버', isMe: true)),
      ])));
      expect(find.text('기다리는 중'), findsOneWidget);
      expect(find.text('한국 (나)'), findsOneWidget);
    });

    testWidgets('대결 결과 줄·실시간 순위·기록·방식 카드', (tester) async {
      var reported = 0;
      var mode = 0;
      String? reaction;
      await tester.pumpWidget(_app(Column(children: [
        const AppBattleStatusBar(rank: 5, score: 0),
        AppReactionBar(onReact: (e) => reaction = e),
        const AppLiveRankRow(rank: 1, name: '안율', score: 245, gained: 113),
        AppBattleResultRow(rank: 2, name: '한국', correctCount: 8, score: 1210, onReport: () => reported++),
        AppModeCard(icon: AppIcons.lightning, title: '빠른 대결', subtitle: '비슷한 실력의 친구와 1:1로 붙어요', highlighted: true, onTap: () => mode++),
        AppBattleRecordCard(
          stats: const [AppStatItem(label: '대결', value: '4'), AppStatItem(label: '승률', value: '33', unit: '%')],
          history: [AppBattleHistoryRow(rankLabel: '1위', highlight: true, title: '수능 필수 영단어 Day 12', subtitle: '11.07 · 4명 중', score: 1320, onTap: () {})],
        ),
      ])));
      expect(find.text('5위'), findsNothing); // 현재 5위는 한 문장으로 읽힌다
      expect(find.text('현재 5위'), findsOneWidget);
      expect(find.text('+113'), findsOneWidget);
      expect(find.text('1,210'), findsOneWidget);
      expect(find.text('1,320점'), findsOneWidget);
      await tester.tap(find.text('신고'));
      await tester.tap(find.text('빠른 대결'));
      await tester.tap(find.text('🔥'));
      expect((reported, mode, reaction), (1, 1, '🔥'));
    });
  });

  group('랭킹', () {
    testWidgets('AppPodium은 1위 받침대를 가장 높게 2·1·3 순서로 놓는다', (tester) async {
      await tester.pumpWidget(_app(const AppPodium(
        first: AppPodiumColumn(rank: 1, name: '조성혁', score: '1,840 XP'),
        second: AppPodiumColumn(rank: 2, name: '양지우', score: '1,732 XP'),
        third: AppPodiumColumn(rank: 3, name: '김민', score: '1,500 XP'),
      )));
      final x = [for (final n in ['양지우', '조성혁', '김민']) tester.getCenter(find.text(n)).dx];
      expect(x, orderedEquals([...x]..sort()));
      expect(find.text('1'), findsOneWidget);
    });

    testWidgets('AppRankingMiniRow와 AppUserLink', (tester) async {
      await tester.pumpWidget(_app(const Column(children: [
        AppRankingMiniRow(rank: 22, name: '양지우', xp: 450, xpChange: 38),
        AppUserLink(name: '양지우', subtitle: '1학년 3반 · 실버'),
      ])));
      expect(find.text('450 XP'), findsOneWidget);
      expect(find.text('+38'), findsOneWidget);
      expect(find.text('1학년 3반 · 실버'), findsOneWidget);
    });

    test('formatThousands', () {
      expect(formatThousands(1320), '1,320');
      expect(formatThousands(999), '999');
      expect(formatThousands(1234567), '1,234,567');
    });
  });

  group('보상', () {
    testWidgets('배지 수·배지·XP 내역', (tester) async {
      await tester.pumpWidget(_app(const Column(children: [
        AppBadgeCounts(counts: {AppMedal.gold: 1, AppMedal.silver: 1, AppMedal.top10: 7}),
        AppBadgeItem(medal: AppMedal.top10, title: '10월 5주차 주간 상위 10%', subtitle: '최종 28위 · 11.02 받음', representative: true),
        AppXpDayHeader(date: '11월 7일 (토)', totalXp: 58),
        AppXpHistoryRow(title: '수능 필수 영단어 Day 12', subtitle: '학습 · 07:40', xp: 34),
      ])));
      expect(find.bySemanticsLabel('상위 10% 7개'), findsOneWidget);
      expect(find.text('대표'), findsOneWidget);
      expect(find.text('+58 XP'), findsOneWidget);
      expect(find.text('+34'), findsOneWidget);
    });

    testWidgets('AppAchievementCard는 달성 여부에 따라 날짜나 진행률을 보여 준다', (tester) async {
      await tester.pumpWidget(_app(const Column(children: [
        AppAchievementCard(icon: Text('📅'), title: '7일 연속 학습', category: '학습', description: '7일 동안 하루도 빠짐없이 학습', current: 7, goal: 7, achievedOn: '2026.11.07'),
        AppAchievementCard(icon: Text('☀️'), title: '아침형 학습자', description: '오늘의 문장 퀴즈를 7일 연속 완료', current: 6, goal: 7),
        AppAchievementProgress(achieved: 6, total: 11, description: '조건을 채우면 자동으로 받아요.'),
      ])));
      expect(find.text('2026.11.07 달성'), findsOneWidget);
      expect(find.text('6/7'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNWidgets(2));
    });
  });

  group('소셜', () {
    testWidgets('AppFriendRow 상태별 버튼', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(_app(Column(children: [
        AppFriendRow.friend(name: '한국', subtitle: '2학년 2반 · Lv.23 골드', onManage: () => taps.add('friend')),
        AppFriendRow.received(name: '두나', onAccept: () => taps.add('accept'), onDecline: () => taps.add('decline')),
        AppFriendRow.sent(name: '세나', onCancel: () => taps.add('cancel')),
        AppFriendRow.blocked(name: '네나', onUnblock: () => taps.add('unblock')),
      ])));
      for (final label in ['친구', '수락', '거절', '요청 취소', '차단 해제']) {
        await tester.tap(find.text(label));
      }
      expect(taps, ['friend', 'accept', 'decline', 'cancel', 'unblock']);
    });

    testWidgets('AppProfileCard는 업적 수와 이번 주 랭킹을 보여 준다', (tester) async {
      await tester.pumpWidget(_app(AppProfileCard(
        name: '옥물결',
        relation: '친구',
        subtitle: '1학년 3반 · Lv.23 골드',
        actions: [AppChipButton(label: '차단', size: AppChipButtonSize.medium, onPressed: () {})],
        achievements: const [
          AppAchievementChip(icon: Text('✏️'), label: '첫걸음'),
          AppAchievementChip(icon: Text('⚡'), label: '첫 승리'),
        ],
        weeklyStats: const [AppStatItem(label: '학교 순위', value: '2위'), AppStatItem(label: '이번 주 XP', value: '1,732')],
      )));
      expect(find.text('업적 2'), findsOneWidget);
      expect(find.text('이번 주 랭킹'), findsOneWidget);
      expect(find.text('1,732'), findsOneWidget);
    });

    testWidgets('AppFriendSearchCard는 검색어를 넘긴다', (tester) async {
      String? query;
      await tester.pumpWidget(_app(AppFriendSearchCard(onSubmitted: (q) => query = q, helperText: '같은 학교 학생만 찾을 수 있어요.')));
      await tester.enterText(find.byType(TextField), '2201');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(query, '2201');
    });
  });

  group('단어팩 · 오답노트 · 홈', () {
    testWidgets('AppWordAddPreview는 개수를 버튼에 쓰고 비면 비활성', (tester) async {
      var added = 0;
      await tester.pumpWidget(_app(Column(children: [
        AppWordAddPreview(entries: const [(term: '영어', meaning: '뜻'), (term: '영어1', meaning: '뜻1')], onAdd: () => added++),
        AppWordAddPreview(entries: const [], onAdd: () => added++),
      ])));
      await tester.tap(find.text('2개 추가하기'));
      await tester.tap(find.text('0개 추가하기'));
      expect(added, 1);
    });

    testWidgets('가져오기와 붙여 넣기 입력', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(_app(Column(children: [
        AppBulkWordInput(onShowExample: () => taps.add('example')),
        AppImportOptions(onImportFile: () => taps.add('file'), onImportPhoto: () => taps.add('photo')),
      ])));
      await tester.tap(find.text('예시 보기'));
      await tester.tap(find.text('CSV·엑셀 파일'));
      await tester.tap(find.text('단어장 사진'));
      expect(taps, ['example', 'file', 'photo']);
    });

    testWidgets('AppWrongNoteCard는 틀린 횟수와 선택을, 졸업 카드는 졸업 표시를 한다', (tester) async {
      bool? selected;
      await tester.pumpWidget(_app(Column(children: [
        AppWrongNoteCard(
          quizType: '영어 4지선다',
          term: 'anticipate',
          meaning: '예상하다, 기대하다',
          wrongCount: 3,
          footnote: '학습 · 11.08',
          selected: false,
          onSelectedChanged: (v) => selected = v,
        ),
        const AppWrongNoteCard(quizType: '한국어 4지선다', term: 'achieve', meaning: '성취하다', wrongCount: 2, footnote: '11.06 졸업', graduated: true),
      ])));
      expect(find.bySemanticsLabel(RegExp('3회 틀림')), findsOneWidget);
      expect(find.text('졸업'), findsOneWidget);
      expect(find.text('틀린 횟수 2회'), findsOneWidget);
      await tester.tap(find.text('anticipate'));
      expect(selected, isTrue);
    });

    testWidgets('AppDashboardHero·AppStatusTile·AppDropdownChip', (tester) async {
      final taps = <String>[];
      await tester.pumpWidget(_app(Column(children: [
        AppDashboardHero(title: '한국님, 오늘도\n단어 10개만 해볼까요?', onStudy: () => taps.add('study'), onBattle: () => taps.add('battle')),
        const Row(children: [
          Expanded(child: AppStatusTile(label: '연속 학습', value: '7', unit: '일')),
          Expanded(child: AppStatusTile(label: '오늘 XP', value: '86', unit: '/500', progress: 86 / 500)),
        ]),
        AppDropdownChip(label: '모든 단어팩', onTap: () => taps.add('dropdown')),
      ])));
      await tester.tap(find.text('학습하기'));
      await tester.tap(find.text('대결하기'));
      await tester.tap(find.text('모든 단어팩'));
      expect(taps, ['study', 'battle', 'dropdown']);
      expect(find.text('86/500'), findsOneWidget);
    });

    testWidgets('AppStatisticsSummary는 기간을 바꾼다', (tester) async {
      var period = 1;
      await tester.pumpWidget(_app(StatefulBuilder(
        builder: (context, setState) => AppStatisticsSummary(
          periods: const ['오늘', '주간', '월간', '전체'],
          selectedPeriod: period,
          onPeriodChanged: (i) => setState(() => period = i),
          items: const [
            AppStatItem(label: '학습한 단어', value: '150', unit: '개'),
            AppStatItem(label: '정답률', value: '82.1', unit: '%'),
          ],
        ),
      )));
      await tester.tap(find.text('월간'));
      await tester.pump();
      expect(period, 2);
      expect(find.text('150 개'), findsOneWidget);
    });
  });

  group('고객 지원', () {
    testWidgets('AppFaqItem은 눌러서 답을 펼친다', (tester) async {
      await tester.pumpWidget(_app(const Column(children: [
        AppFaqItem(question: '오답노트에서 단어가 사라졌어요', answer: '3번 연속 맞히면 졸업해요.'),
        AppTermsSection(title: '수신 내용', body: '새 단어팩 출시, 학교 단어 대회, 이벤트 소식'),
      ])));
      expect(find.text('3번 연속 맞히면 졸업해요.'), findsNothing);
      await tester.tap(find.text('오답노트에서 단어가 사라졌어요'));
      await tester.pump();
      expect(find.text('3번 연속 맞히면 졸업해요.'), findsOneWidget);
      expect(find.text('수신 내용'), findsOneWidget);
    });
  });
}
