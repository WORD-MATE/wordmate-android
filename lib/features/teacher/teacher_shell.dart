import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// 교사 하단 탭. Figma App-교사 `교사 메인` 탭 바.
enum TeacherTab { home, wordPacks, classroom, my }

/// 교사용 메인 화면. 학생 [MainShell]과 같은 방식으로 탭 상태를 유지한다.
class TeacherShell extends StatefulWidget {
  const TeacherShell({super.key, required this.tabs, this.initialTab = TeacherTab.home});

  final Map<TeacherTab, WidgetBuilder> tabs;
  final TeacherTab initialTab;

  static final items = [
    AppTabBar.defaultItems[0],
    AppTabBar.defaultItems[1],
    const AppTabItem(icon: AppIcons.participant, label: '학급'),
    AppTabBar.defaultItems[4],
  ];

  /// 탭 안의 화면에서 다른 탭으로 옮긴다.
  static void selectTab(BuildContext context, TeacherTab tab) =>
      context.findAncestorStateOfType<_TeacherShellState>()?.select(tab);

  @override
  State<TeacherShell> createState() => _TeacherShellState();
}

class _TeacherShellState extends State<TeacherShell> {
  late TeacherTab _current = widget.initialTab;
  late final Set<TeacherTab> _opened = {widget.initialTab};

  void select(TeacherTab tab) => setState(() {
        _current = tab;
        _opened.add(tab);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _current.index,
        children: [
          for (final tab in TeacherTab.values)
            _opened.contains(tab) ? Builder(builder: widget.tabs[tab]!) : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        items: TeacherShell.items,
        currentIndex: _current.index,
        onTap: (i) => select(TeacherTab.values[i]),
      ),
    );
  }
}
