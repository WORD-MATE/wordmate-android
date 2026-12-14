import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'word_pack_models.dart';

/// 단어팩 목록 탭.
enum WordPackTab { official, mine }

/// Figma App-학생 `단어팩 기본 단어팩` · `단어팩 내 단어팩` · `검색 결과 없음`.
///
/// 위 `기본 단어팩 | 내 단어팩` 탭, 이름 검색, (기본) 분류 칩 또는 (내) `새 단어팩` 버튼, 카드 목록.
/// 검색어·분류·탭이 바뀌면 콜백으로 알리고, 결과는 [packs]로 다시 받는다.
class WordPackListScreen extends StatefulWidget {
  const WordPackListScreen({
    super.key,
    required this.packs,
    required this.categories,
    required this.onQueryChanged,
    required this.onOpenPack,
    required this.onCreatePack,
    required this.onNotifications,
    this.initialTab = WordPackTab.official,
    this.hasUnreadNotifications = false,
    this.onRetry,
    this.onLoadMore,
  });

  final ViewState<List<WordPackSummary>> packs;

  /// 기본 단어팩 분류. `전체`는 화면이 앞에 붙인다.
  final List<WordPackCategory> categories;

  /// 탭 · 분류(null이면 전체) · 검색어가 바뀔 때.
  final void Function(WordPackTab tab, String? categoryId, String query) onQueryChanged;

  final ValueChanged<WordPackSummary> onOpenPack;
  final VoidCallback onCreatePack;
  final VoidCallback onNotifications;
  final WordPackTab initialTab;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;
  final VoidCallback? onLoadMore;

  @override
  State<WordPackListScreen> createState() => _WordPackListScreenState();
}

class _WordPackListScreenState extends State<WordPackListScreen> {
  late WordPackTab _tab = widget.initialTab;
  String? _categoryId;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _notify() => widget.onQueryChanged(_tab, _tab == WordPackTab.official ? _categoryId : null, _search.text.trim());

  @override
  Widget build(BuildContext context) {
    final searching = _search.text.trim().isNotEmpty;
    return Scaffold(
      appBar: AppTopBar.title(title: '단어팩', actions: [
        AppIconButton(
          icon: AppIcons.notification,
          tooltip: '알림',
          showDot: widget.hasUnreadNotifications,
          onPressed: widget.onNotifications,
        ),
      ]),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: [
                AppSegmentedTab(
                  labels: const ['기본 단어팩', '내 단어팩'],
                  selectedIndex: _tab.index,
                  onChanged: (i) {
                    setState(() => _tab = WordPackTab.values[i]);
                    _notify();
                  },
                ),
                AppSearchInput(
                  controller: _search,
                  hintText: '단어팩 이름으로 검색',
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _notify(),
                ),
                if (_tab == WordPackTab.official && widget.categories.isNotEmpty)
                  AppFilterChipBar(children: [
                    AppFilterChip(label: '전체', selected: _categoryId == null, onTap: () => _selectCategory(null)),
                    for (final c in widget.categories)
                      AppFilterChip(label: c.name, selected: _categoryId == c.id, onTap: () => _selectCategory(c.id)),
                  ]),
                if (_tab == WordPackTab.mine)
                  AppButton(label: '새 단어팩', leadingIcon: AppIcons.plus, size: AppButtonSize.small, expanded: true, onPressed: widget.onCreatePack),
              ],
            ),
          ),
          Expanded(
            child: ViewStateBuilder<List<WordPackSummary>>(
              state: widget.packs,
              onRetry: widget.onRetry,
              isEmpty: (list) => list.isEmpty,
              empty: searching
                  ? const AppEmptyView(icon: AppIcons.vocabularyBook, title: '검색 결과가 없어요')
                  : _tab == WordPackTab.mine
                      ? const AppEmptyView(
                          icon: AppIcons.vocabularyBook,
                          title: '아직 만든 단어팩이 없어요',
                          message: '외우고 싶은 단어를 모아 나만의 단어팩을 만들어 보세요.',
                        )
                      : const AppEmptyView(icon: AppIcons.vocabularyBook, title: '단어팩이 없어요'),
              builder: (context, packs) => NotificationListener<ScrollNotification>(
                onNotification: (n) {
                  if (widget.onLoadMore != null && n.metrics.extentAfter < 200) widget.onLoadMore!();
                  return false;
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
                  itemCount: packs.length,
                  separatorBuilder: (_, _) => Gap.h(AppSpacing.s8),
                  itemBuilder: (context, i) {
                    final p = packs[i];
                    return AppWordPackCard(
                      title: p.title,
                      description: p.description,
                      wordCount: p.wordCount,
                      progress: p.progress,
                      shared: p.shared,
                      onTap: () => widget.onOpenPack(p),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectCategory(String? id) {
    setState(() => _categoryId = id);
    _notify();
  }
}
