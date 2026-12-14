import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/app/app.dart';
import 'package:wordmate/app/main_shell.dart';
import 'package:wordmate/common/view_state.dart';
import 'package:wordmate/config/app_config.dart';
import 'package:wordmate/common/widgets/state_views.dart';
import 'package:wordmate/design_system/design_system.dart';

Widget _app(Widget child) => MaterialApp(theme: buildAppTheme(), home: Scaffold(body: child));

void main() {
  testWidgets('MainShell은 탭을 눌러 화면을 바꾼다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MainShell(tabs: {for (final t in MainTab.values) t: (context) => Text('tab-${t.name}')}),
    ));
    expect(find.text('tab-home'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('랭킹'));
    await tester.pump();
    expect(find.text('tab-ranking'), findsOneWidget);
  });

  testWidgets('WordMateApp은 로그인에서 시작한다', (tester) async {
    await tester.pumpWidget(const WordMateApp(
      config: AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'http://localhost', appVersion: '1.0.0'),
    ));
    expect(find.text('DataGSM으로 로그인'), findsOneWidget);
  });

  testWidgets('ViewStateBuilder는 상태별로 로딩·오류·빈 화면·내용을 그린다', (tester) async {
    Widget build(ViewState<List<int>> state, {VoidCallback? retry}) => _app(ViewStateBuilder<List<int>>(
          state: state,
          onRetry: retry,
          isEmpty: (d) => d.isEmpty,
          empty: const AppEmptyView(title: '비어 있어요'),
          builder: (context, d) => Text('count ${d.length}'),
        ));

    await tester.pumpWidget(build(const ViewState.loading()));
    expect(find.byType(AppLoadingView), findsOneWidget);

    var retried = 0;
    await tester.pumpWidget(build(const ViewState.failure('네트워크 오류'), retry: () => retried++));
    expect(find.text('네트워크 오류'), findsOneWidget);
    await tester.tap(find.text('다시 시도'));
    expect(retried, 1);

    await tester.pumpWidget(build(const ViewState.data([])));
    expect(find.text('비어 있어요'), findsOneWidget);

    await tester.pumpWidget(build(const ViewState.data([1, 2])));
    expect(find.text('count 2'), findsOneWidget);
  });
}
