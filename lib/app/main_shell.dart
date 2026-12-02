import 'package:flutter/material.dart';

import '../design_system/design_system.dart';

/// 하단 탭 순서. Figma `App/Navigation/Tab-bar`와 같다.
enum MainTab { home, wordPacks, battle, ranking, my }

/// 하단 탭이 있는 메인 화면. 탭마다 화면 상태를 유지한다.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialTab = MainTab.home, this.tabs});

  final MainTab initialTab;

  /// 탭별 화면. 지정하지 않으면 [defaultTabs].
  final Map<MainTab, WidgetBuilder>? tabs;

  /// 기능별 화면이 붙기 전의 빈 탭.
  static final Map<MainTab, WidgetBuilder> defaultTabs = {
    for (final tab in MainTab.values) tab: (context) => _EmptyTab(label: AppTabBar.defaultItems[tab.index].label),
  };

  /// 탭 안의 화면에서 다른 탭으로 옮긴다.
  static void selectTab(BuildContext context, MainTab tab) =>
      context.findAncestorStateOfType<_MainShellState>()?.select(tab);

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late MainTab _current = widget.initialTab;

  /// 한 번이라도 연 탭만 만든다.
  late final Set<MainTab> _opened = {widget.initialTab};

  void select(MainTab tab) => setState(() {
        _current = tab;
        _opened.add(tab);
      });

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs ?? MainShell.defaultTabs;
    return Scaffold(
      body: IndexedStack(
        index: _current.index,
        children: [
          for (final tab in MainTab.values)
            _opened.contains(tab) ? Builder(builder: tabs[tab]!) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        items: AppTabBar.defaultItems,
        currentIndex: _current.index,
        onTap: (i) => select(MainTab.values[i]),
      ),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppTopBar.title(title: label));
  }
}
