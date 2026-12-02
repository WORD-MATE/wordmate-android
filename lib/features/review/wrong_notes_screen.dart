import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'review_models.dart';

enum WrongNoteTab { active, graduated }

enum WrongNoteSort {
  recent('최근 틀린 순'),
  mostWrong('많이 틀린 순');

  const WrongNoteSort(this.label);

  final String label;
}

/// 오답노트 동작들.
class WrongNotesActions {
  const WrongNotesActions({
    required this.onBack,
    required this.onQueryChanged,
    required this.onPickPack,
    required this.onPickPeriod,
    required this.onPickSource,
    required this.onStudy,
    required this.onGraduate,
    required this.onDelete,
    required this.onOpen,
  });

  final VoidCallback onBack;

  /// 탭 · 문제 방식(null이면 전체) · 정렬이 바뀔 때.
  final void Function(WrongNoteTab tab, String? filterId, WrongNoteSort sort) onQueryChanged;
  final VoidCallback onPickPack;
  final VoidCallback onPickPeriod;
  final VoidCallback onPickSource;

  /// 고른 카드만(비면 지금 목록 전체) 다시 풀기.
  final ValueChanged<Set<String>> onStudy;
  final ValueChanged<Set<String>> onGraduate;
  final ValueChanged<Set<String>> onDelete;
  final ValueChanged<WrongNote> onOpen;
}

/// Figma App-학생 `오답노트` · `선택` · `졸업`.
///
/// 오답/졸업 탭, 단어팩·기간·출처 드롭다운, 문제 방식 칩, 정렬, `전체 다시 풀기`, 두 줄 카드.
/// 카드의 원을 누르면 선택 모드가 되어 아래에 `N개 선택 · 졸업 · 삭제` 막대가 뜬다.
class WrongNotesScreen extends StatefulWidget {
  const WrongNotesScreen({super.key, required this.state, required this.actions, this.scope = const WrongNoteScope(), this.onRetry});

  final ViewState<WrongNotesData> state;
  final WrongNotesActions actions;
  final WrongNoteScope scope;
  final VoidCallback? onRetry;

  @override
  State<WrongNotesScreen> createState() => _WrongNotesScreenState();
}

class _WrongNotesScreenState extends State<WrongNotesScreen> {
  WrongNoteTab _tab = WrongNoteTab.active;
  String? _filterId;
  WrongNoteSort _sort = WrongNoteSort.recent;
  final _selected = <String>{};

  void _notify() => widget.actions.onQueryChanged(_tab, _filterId, _sort);

  @override
  Widget build(BuildContext context) {
    final a = widget.actions;
    final data = widget.state.dataOrNull;
    final active = _tab == WrongNoteTab.active;
    return Scaffold(
      appBar: AppTopBar.back(title: '오답노트', onBack: a.onBack),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, 96),
            children: [
              Text('틀린 단어는 문제 방식별로 따로 보관돼요. 외운 단어는 졸업시켜 정리하세요.', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
              Gap.h(AppSpacing.s12),
              AppSegmentedTab(
                labels: ['오답 ${data?.activeCount ?? ''}'.trim(), '졸업 ${data?.graduatedCount ?? ''}'.trim()],
                selectedIndex: _tab.index,
                onChanged: (i) {
                  setState(() {
                    _tab = WrongNoteTab.values[i];
                    _selected.clear();
                  });
                  _notify();
                },
              ),
              Gap.h(AppSpacing.s12),
              if (active) ..._activeHeader(data),
              if (!active) ...[
                Text('졸업한 단어를 다시 틀리면 오답 목록으로 돌아와요.', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                Gap.h(AppSpacing.s12),
              ],
              ViewStateBuilder<WrongNotesData>(
                state: widget.state,
                onRetry: widget.onRetry,
                isEmpty: (d) => d.notes.isEmpty,
                empty: AppEmptyView(
                  icon: AppIcons.wrongNotes,
                  title: active ? '틀린 단어가 없어요' : '아직 졸업한 단어가 없어요',
                  message: active ? '학습하다 틀린 단어가 여기에 모여요.' : '오답 단어를 외웠다면 졸업시켜 보세요.',
                ),
                builder: (context, d) => _Grid(
                  notes: d.notes,
                  graduated: !active,
                  selected: active ? _selected : null,
                  onToggle: (id, v) => setState(() => v ? _selected.add(id) : _selected.remove(id)),
                  onOpen: a.onOpen,
                ),
              ),
            ],
          ),
          if (active && _selected.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.s16,
              child: Center(
                child: _SelectionBar(
                  count: _selected.length,
                  onGraduate: () => a.onGraduate(Set.of(_selected)),
                  onDelete: () => a.onDelete(Set.of(_selected)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _activeHeader(WrongNotesData? data) {
    final a = widget.actions;
    return [
      Row(
        spacing: AppSpacing.s6,
        children: [
          Expanded(
            child: AppDropdownChip(label: widget.scope.packLabel, onTap: a.onPickPack),
          ),
          Expanded(
            child: AppDropdownChip(label: widget.scope.periodLabel, onTap: a.onPickPeriod),
          ),
          Expanded(
            child: AppDropdownChip(label: widget.scope.sourceLabel, onTap: a.onPickSource),
          ),
        ],
      ),
      Gap.h(AppSpacing.s12),
      if (data != null && data.filters.isNotEmpty) ...[
        AppFilterChipBar(
          children: [
            for (final f in data.filters)
              AppFilterChip(
                label: f.label,
                count: f.count,
                selected: _filterId == f.id,
                onTap: () {
                  setState(() => _filterId = f.id);
                  _notify();
                },
              ),
          ],
        ),
        Gap.h(AppSpacing.s12),
      ],
      Row(
        children: [
          IntrinsicWidth(
            child: AppSegmentedTab(
              labels: [for (final s in WrongNoteSort.values) s.label],
              selectedIndex: _sort.index,
              onChanged: (i) {
                setState(() => _sort = WrongNoteSort.values[i]);
                _notify();
              },
            ),
          ),
          const Spacer(),
          AppChipButton(
            label: _selected.isEmpty ? '전체 다시 풀기' : '${_selected.length}개 다시 풀기',
            icon: AppIcons.reviewAgain,
            variant: AppChipButtonVariant.primary,
            size: AppChipButtonSize.medium,
            onPressed: (data?.notes.isEmpty ?? true) ? null : () => a.onStudy(Set.of(_selected)),
          ),
        ],
      ),
      Gap.h(AppSpacing.s12),
    ];
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.notes, required this.graduated, required this.selected, required this.onToggle, required this.onOpen});

  final List<WrongNote> notes;
  final bool graduated;
  final Set<String>? selected;
  final void Function(String id, bool selected) onToggle;
  final ValueChanged<WrongNote> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.s8) / 2;
        return Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final n in notes)
              SizedBox(
                width: w,
                child: AppWrongNoteCard(
                  quizType: n.quizTypeLabel,
                  term: n.term,
                  meaning: n.meaning,
                  wrongCount: n.wrongCount,
                  footnote: n.footnote,
                  graduated: graduated,
                  selected: selected?.contains(n.id),
                  onSelectedChanged: selected == null ? null : (v) => onToggle(n.id, v),
                  onTap: selected != null && selected!.isNotEmpty ? null : () => onOpen(n),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 선택 모드 아래 떠 있는 막대 — `N개 선택 · 졸업 · 삭제`.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.count, required this.onGraduate, required this.onDelete});

  final int count;
  final VoidCallback onGraduate;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      elevation: 6,
      shadowColor: PaletteAlpha.gray18A40,
      borderRadius: AppRadius.all(AppRadius.r8),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s4,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
              child: Text('$count개 선택', style: AppText.caption12.bold),
            ),
            AppChipButton(
              label: '졸업',
              icon: AppIcons.graduateWord,
              variant: AppChipButtonVariant.plain,
              size: AppChipButtonSize.medium,
              onPressed: onGraduate,
            ),
            Material(
              color: AppColors.error,
              borderRadius: AppRadius.all(AppRadius.r4),
              child: InkWell(
                onTap: onDelete,
                borderRadius: AppRadius.all(AppRadius.r4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10, vertical: AppSpacing.s6),
                  child: Row(
                    spacing: AppSpacing.s4,
                    children: [
                      const AppIcon(AppIcons.delete, size: 14, color: Palette.gray01),
                      Text('삭제', style: AppText.caption12.bold.copyWith(color: Palette.gray01)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 오답노트 삭제 확인. 삭제하면 true.
Future<bool> showWrongNoteDeleteSheet(BuildContext context, {required int count}) {
  return showAppConfirmSheet(
    context,
    title: '$count개를 오답노트에서 지울까요?',
    message: '지운 단어는 다시 틀리기 전까지 오답노트에 나오지 않아요.',
    confirmLabel: '삭제',
    cancelLabel: '취소',
    destructive: true,
  );
}
