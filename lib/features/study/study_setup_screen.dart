import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'study_models.dart';

/// Figma App-학생 `학습 설정` → `학습 설정 - 출제 옵션`.
///
/// 1단계에서 학습 방식을 고르고 `다음`, 2단계에서 출제 방향·문항 수·순서 섞기를 정해 시작한다.
/// 플래시카드는 출제 방향만 고른다.
class StudySetupScreen extends StatefulWidget {
  const StudySetupScreen({super.key, required this.state, required this.onBack, required this.onStart, this.onRetry});

  final ViewState<StudySetupData> state;
  final VoidCallback onBack;
  final ValueChanged<StudyOptions> onStart;
  final VoidCallback? onRetry;

  @override
  State<StudySetupScreen> createState() => _StudySetupScreenState();
}

class _StudySetupScreenState extends State<StudySetupScreen> {
  static const _counts = [10, 20];

  StudyMode? _mode;
  bool _optionsStep = false;
  QuizDirection _direction = QuizDirection.enToKo;
  int? _count = _counts.first;
  bool _shuffle = true;

  @override
  Widget build(BuildContext context) {
    final data = widget.state.dataOrNull;
    return PopScope(
      canPop: !_optionsStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _optionsStep = false);
      },
      child: Scaffold(
        appBar: AppTopBar.back(
          title: '학습 설정',
          onBack: _optionsStep ? () => setState(() => _optionsStep = false) : widget.onBack,
        ),
        body: ViewStateBuilder<StudySetupData>(
          state: widget.state,
          onRetry: widget.onRetry,
          builder: (context, data) => ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: _optionsStep ? _options(data) : _modes(data),
          ),
        ),
        bottomNavigationBar: data == null
            ? null
            : AppBottomCta(children: [
                if (_optionsStep)
                  AppButton(label: _startLabel(data), expanded: true, onPressed: () => widget.onStart(_result()))
                else
                  AppButton(
                    label: '다음',
                    expanded: true,
                    onPressed: _mode == null ? null : () => setState(() => _optionsStep = true),
                  ),
              ]),
      ),
    );
  }

  List<Widget> _modes(StudySetupData data) => [
        Text('${data.packTitle} · ${data.wordCount}단어', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
        Gap.h(AppSpacing.s16),
        Text('학습 방식', style: AppText.body13.bold),
        Gap.h(AppSpacing.s8),
        for (final m in StudyMode.values)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s8),
            child: _ModeOption(mode: m, selected: _mode == m, onTap: () => setState(() => _mode = m)),
          ),
      ];

  List<Widget> _options(StudySetupData data) => [
        Text('${data.packTitle} · ${_mode!.label}', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
        Gap.h(AppSpacing.s16),
        _Label('출제 방향'),
        _Segments<QuizDirection>(
          values: QuizDirection.values,
          selected: _direction,
          label: (d) => d.label,
          onChanged: (d) => setState(() => _direction = d),
        ),
        if (_mode != StudyMode.flashcard) ...[
          Gap.h(AppSpacing.s24),
          _Label('문항 수'),
          _Segments<int?>(
            values: [
              for (final c in _counts)
                if (c < data.wordCount) c,
              null,
            ],
            selected: _count != null && _count! >= data.wordCount ? null : _count,
            label: (c) => c == null ? '전체 ${data.wordCount}' : '$c문항',
            onChanged: (c) => setState(() => _count = c),
          ),
          Gap.h(AppSpacing.s24),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
            child: AppToggleRow(
              title: '순서 섞기',
              subtitle: '끄면 단어팩 순서대로 나와요',
              value: _shuffle,
              onChanged: (v) => setState(() => _shuffle = v),
            ),
          ),
        ],
      ];

  int _questionCount(StudySetupData data) =>
      _mode == StudyMode.flashcard || _count == null || _count! >= data.wordCount ? data.wordCount : _count!;

  String _startLabel(StudySetupData data) =>
      _mode == StudyMode.flashcard ? '${data.wordCount}장 시작하기' : '${_questionCount(data)}문항 시작하기';

  StudyOptions _result() => StudyOptions(
        mode: _mode!,
        direction: _direction,
        count: _mode == StudyMode.flashcard ? null : _count,
        shuffle: _mode == StudyMode.flashcard ? false : _shuffle,
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s8),
        child: Text(text, style: AppText.body13.bold),
      );
}

/// 내용 너비만큼만 차지하는 [AppSegmentedTab].
class _Segments<T> extends StatelessWidget {
  const _Segments({required this.values, required this.selected, required this.label, required this.onChanged});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: IntrinsicWidth(
        child: AppSegmentedTab(
          labels: [for (final v in values) label(v)],
          selectedIndex: values.indexOf(selected).clamp(0, values.length - 1),
          onChanged: (i) => onChanged(values[i]),
        ),
      ),
    );
  }
}

/// 학습 방식 카드 — 아이콘 상자 · 이름 · 설명 · 보상, 오른쪽 위 선택 원.
class _ModeOption extends StatelessWidget {
  const _ModeOption({required this.mode, required this.selected, required this.onTap});

  final StudyMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (mode) {
      StudyMode.flashcard => (AppIcons.flashcards, AppColors.info),
      StudyMode.choice => (AppIcons.multipleChoice, AppColors.error),
      StudyMode.typing => (AppIcons.keyboard, AppColors.favorite),
    };
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.surfaceSubtle : AppColors.surface,
        borderRadius: AppRadius.all(AppRadius.r8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s4,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
                        child: Padding(padding: const EdgeInsets.all(AppSpacing.s6), child: AppIcon(icon, size: 18, color: color)),
                      ),
                      Gap.h(AppSpacing.s8),
                      Text(mode.label, style: AppText.body15.bold),
                      Text(mode.description, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                      Text(mode.reward, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                AppCheckbox(value: selected, onChanged: (_) => onTap(), semanticLabel: mode.label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
