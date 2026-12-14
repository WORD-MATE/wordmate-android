import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'word_pack_models.dart';

/// 단어팩 상세의 동작들.
class WordPackDetailActions {
  const WordPackDetailActions({
    required this.onBack,
    required this.onStudy,
    required this.onSpeak,
    required this.onToggleStar,
    this.onAddWords,
    this.onEditWord,
    this.onDeleteWord,
    this.onShare,
    this.onEditPack,
    this.onDeletePack,
    this.onReport,
    this.onNotifications,
  });

  final VoidCallback onBack;
  final VoidCallback onStudy;
  final ValueChanged<WordItem> onSpeak;
  final ValueChanged<WordItem> onToggleStar;

  // 내 단어팩
  final VoidCallback? onAddWords;
  final ValueChanged<WordItem>? onEditWord;
  final ValueChanged<WordItem>? onDeleteWord;
  final VoidCallback? onShare;
  final VoidCallback? onEditPack;
  final VoidCallback? onDeletePack;

  // 기본·공유받은 단어팩
  final VoidCallback? onReport;

  final VoidCallback? onNotifications;
}

/// Figma App-학생 `단어` · `뜻 가리기` · `조회`(내 단어팩).
///
/// 제목 아래 설명 줄, 암기 상태 칩(개수), 검색·`뜻 가리기`, 단어 목록, 아래 `학습 시작`(+ `단어 추가`).
class WordPackDetailScreen extends StatefulWidget {
  const WordPackDetailScreen({
    super.key,
    required this.pack,
    required this.words,
    required this.actions,
    this.title,
    this.onRetry,
  });

  final ViewState<WordPackDetail> pack;
  final ViewState<List<WordItem>> words;
  final WordPackDetailActions actions;

  /// 불러오기 전에도 보여 줄 제목(목록에서 넘겨받은 값).
  final String? title;

  final VoidCallback? onRetry;

  @override
  State<WordPackDetailScreen> createState() => _WordPackDetailScreenState();
}

class _WordPackDetailScreenState extends State<WordPackDetailScreen> {
  MemoryStatus? _status;
  bool _hideMeaning = false;
  final _revealed = <String>{};
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<WordItem> _filter(List<WordItem> words) {
    final q = _search.text.trim().toLowerCase();
    return [
      for (final w in words)
        if ((_status == null || w.status == _status) &&
            (q.isEmpty || w.term.toLowerCase().contains(q) || w.meaning.toLowerCase().contains(q)))
          w,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.actions;
    final pack = widget.pack.dataOrNull;
    final editable = pack?.editable ?? false;
    return Scaffold(
      appBar: AppTopBar.back(
        title: pack?.title ?? widget.title ?? '',
        onBack: a.onBack,
        actions: [
          if (editable) ...[
            if (a.onShare != null) AppIconButton(icon: AppIcons.share, tooltip: '공유', onPressed: a.onShare),
            if (a.onEditPack != null) AppIconButton(icon: AppIcons.edit, tooltip: '단어팩 수정', onPressed: a.onEditPack),
            if (a.onDeletePack != null) AppIconButton(icon: AppIcons.delete, tooltip: '단어팩 삭제', onPressed: a.onDeletePack),
          ] else if (pack != null && a.onReport != null)
            AppIconButton(icon: AppIcons.report, tooltip: '단어팩 신고', onPressed: a.onReport),
          if (a.onNotifications != null) AppIconButton(icon: AppIcons.notification, tooltip: '알림', onPressed: a.onNotifications),
        ],
      ),
      body: ViewStateBuilder<WordPackDetail>(
        state: widget.pack,
        onRetry: widget.onRetry,
        builder: (context, pack) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s12),
              child: Text(pack.subtitle, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
            ),
            AppFilterChipBar(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              children: [
                AppFilterChip(label: '전체', count: pack.totalCount, selected: _status == null, onTap: () => setState(() => _status = null)),
                for (final s in MemoryStatus.values)
                  AppFilterChip(
                    label: s.label,
                    count: pack.statusCounts[s] ?? 0,
                    leading: _StatusDot(status: s),
                    selected: _status == s,
                    onTap: () => setState(() => _status = s),
                  ),
              ],
            ),
            Gap.h(AppSpacing.s12),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.top(AppRadius.r8)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                      child: Row(
                        spacing: AppSpacing.s12,
                        children: [
                          Expanded(
                            child: AppSearchInput(
                              controller: _search,
                              hintText: '단어나 뜻으로 찾기',
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          Text('뜻 가리기', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                          AppSwitch(
                            value: _hideMeaning,
                            semanticLabel: '뜻 가리기',
                            onChanged: (v) => setState(() {
                              _hideMeaning = v;
                              _revealed.clear();
                            }),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ViewStateBuilder<List<WordItem>>(
                        state: widget.words,
                        onRetry: widget.onRetry,
                        isEmpty: (list) => _filter(list).isEmpty,
                        empty: AppEmptyView(
                          title: _search.text.trim().isEmpty && _status == null ? '아직 단어가 없어요' : '찾는 단어가 없어요',
                        ),
                        builder: (context, words) {
                          final list = _filter(words);
                          return ListView.builder(
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final w = list[i];
                              return AppVocabularyRow(
                                term: w.term,
                                meaning: w.meaning,
                                starred: w.starred,
                                meaningHidden: _hideMeaning && !_revealed.contains(w.id),
                                onRevealMeaning: () => setState(() => _revealed.add(w.id)),
                                onSpeak: () => a.onSpeak(w),
                                onToggleStar: () => a.onToggleStar(w),
                                onEdit: editable && a.onEditWord != null ? () => a.onEditWord!(w) : null,
                                onDelete: editable && a.onDeleteWord != null ? () => a.onDeleteWord!(w) : null,
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: pack == null
          ? null
          : AppBottomCta(children: [
              AppButton(label: '학습 시작', expanded: true, onPressed: pack.totalCount == 0 ? null : a.onStudy),
              if (editable && a.onAddWords != null)
                AppButton(
                  label: '단어 추가',
                  leadingIcon: AppIcons.plus,
                  variant: AppButtonVariant.secondary,
                  expanded: true,
                  onPressed: a.onAddWords,
                ),
            ]),
    );
  }
}

/// 암기 상태 점 — 새 단어 회색, 학습 중 주황, 암기 완료 연두.
class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.status});

  final MemoryStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      MemoryStatus.newWord => AppColors.textTertiary,
      MemoryStatus.learning => AppColors.favorite,
      MemoryStatus.memorized => AppColors.primary,
    };
    return Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
  }
}
