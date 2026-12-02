import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/common/widgets/report_sheet.dart';
import 'package:wordmate/design_system/design_system.dart';
import 'package:wordmate/features/word_packs/word_add_screen.dart';
import 'package:wordmate/features/word_packs/word_pack_detail_screen.dart';
import 'package:wordmate/features/word_packs/word_pack_list_screen.dart';
import 'package:wordmate/features/word_packs/word_pack_models.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: child);

const _pack = WordPackDetail(
  id: 'p1',
  title: '테스트 팩',
  subtitle: '내 단어팩 · 2단어',
  editable: true,
  statusCounts: {MemoryStatus.newWord: 1, MemoryStatus.learning: 1, MemoryStatus.memorized: 0},
);

const _words = [
  WordItem(id: 'w1', term: 'alpha', meaning: '첫째', status: MemoryStatus.newWord),
  WordItem(id: 'w2', term: 'beta', meaning: '둘째', status: MemoryStatus.learning),
];

WordPackDetailActions _actions({ValueChanged<WordItem>? onDeleteWord, VoidCallback? onReport}) => WordPackDetailActions(
      onBack: () {},
      onStudy: () {},
      onSpeak: (_) {},
      onToggleStar: (_) {},
      onAddWords: () {},
      onEditWord: (_) {},
      onDeleteWord: onDeleteWord ?? (_) {},
      onReport: onReport,
    );

void main() {
  testWidgets('WordPackListScreen은 탭·검색을 알리고 빈 검색 결과를 안내한다', (tester) async {
    final queries = <(WordPackTab, String?, String)>[];
    await tester.pumpWidget(_app(WordPackListScreen(
      packs: const ViewState.data([]),
      categories: const [WordPackCategory(id: 'c1', name: '수능')],
      onQueryChanged: (t, c, q) => queries.add((t, c, q)),
      onOpenPack: (_) {},
      onCreatePack: () {},
      onNotifications: () {},
    )));
    await tester.tap(find.text('수능'));
    expect(queries.last, (WordPackTab.official, 'c1', ''));

    await tester.enterText(find.byType(EditableText), '없음');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(queries.last.$3, '없음');
    expect(find.text('검색 결과가 없어요'), findsOneWidget);

    await tester.tap(find.text('내 단어팩'));
    await tester.pump();
    expect(queries.last.$1, WordPackTab.mine);
    expect(find.text('새 단어팩'), findsOneWidget);
    expect(find.text('수능'), findsNothing);
  });

  testWidgets('WordPackDetailScreen은 상태 칩으로 거르고 뜻을 가린다', (tester) async {
    WordItem? deleted;
    await tester.pumpWidget(_app(WordPackDetailScreen(
      pack: const ViewState.data(_pack),
      words: const ViewState.data(_words),
      actions: _actions(onDeleteWord: (w) => deleted = w),
    )));
    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsOneWidget);
    expect(find.text('단어 추가'), findsOneWidget);

    await tester.tap(find.text('학습 중'));
    await tester.pump();
    expect(find.text('alpha'), findsNothing);
    expect(find.text('beta'), findsOneWidget);

    await tester.tap(find.byType(AppSwitch));
    await tester.pump();
    expect(find.text('둘째'), findsNothing);
    await tester.tap(find.bySemanticsLabel('뜻 보기'));
    await tester.pump();
    expect(find.text('둘째'), findsOneWidget);

    await tester.tap(find.byTooltip('beta 삭제'));
    expect(deleted?.id, 'w2');
  });

  testWidgets('기본 단어팩 상세는 신고 버튼만 있고 단어 수정이 없다', (tester) async {
    var reports = 0;
    await tester.pumpWidget(_app(WordPackDetailScreen(
      pack: const ViewState.data(WordPackDetail(
        id: 'p2',
        title: '기본',
        subtitle: '기본 단어팩',
        editable: false,
        statusCounts: {MemoryStatus.newWord: 2},
      )),
      words: const ViewState.data(_words),
      actions: _actions(onReport: () => reports++),
    )));
    expect(find.byTooltip('alpha 삭제'), findsNothing);
    expect(find.text('단어 추가'), findsNothing);
    await tester.tap(find.byTooltip('단어팩 신고'));
    expect(reports, 1);
  });

  testWidgets('신고 시트는 기타를 고르면 이유를 써야 켜진다', (tester) async {
    ReportInput? result;
    await tester.pumpWidget(_app(Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () async => result = await showReportSheet(context, title: '신고할까요?'),
          child: const Text('open'),
        ),
      ),
    )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('기타'));
    await tester.pump();
    await tester.tap(find.text('신고하기'));
    await tester.pump();
    expect(result, isNull);

    await tester.enterText(find.byType(EditableText), '사유');
    await tester.pump();
    await tester.tap(find.text('신고하기'));
    await tester.pumpAndSettle();
    expect(result?.reason.label, '기타');
    expect(result?.detail, '사유');
  });

  test('parseBulkWords는 / 또는 , 로 영어와 뜻을 나눈다', () {
    expect(parseBulkWords('apple / 사과, 능금\ntake off / 이륙하다\nhabit, 습관\n\n뜻없음 /'), [
      (term: 'apple', meaning: '사과, 능금'),
      (term: 'take off', meaning: '이륙하다'),
      (term: 'habit', meaning: '습관'),
    ]);
  });

  testWidgets('WordAddScreen은 입력을 미리보기로 보여 주고 보낸다', (tester) async {
    List<AppWordEntry>? added;
    await tester.pumpWidget(_app(WordAddScreen(
      onBack: () {},
      onAdd: (e) => added = e,
      onImportFile: () {},
      onImportPhoto: () {},
    )));
    await tester.enterText(find.byType(EditableText).first, 'apple / 사과\nhabit, 습관');
    await tester.pump();
    await tester.ensureVisible(find.text('2개 추가하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2개 추가하기'));
    expect(added?.length, 2);
  });
}
