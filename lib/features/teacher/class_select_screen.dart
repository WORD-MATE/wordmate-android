import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'teacher_models.dart';

/// Figma App-교사 `로그인 회원가입 후 뜨는 화면` · `반 선택` — 담당 반 고르기.
class ClassSelectScreen extends StatefulWidget {
  const ClassSelectScreen({
    super.key,
    required this.state,
    required this.onSave,
    this.onBack,
    this.saving = false,
    this.onRetry,
  });

  final ViewState<ClassSelectData> state;
  final ValueChanged<Set<String>> onSave;
  final VoidCallback? onBack;
  final bool saving;
  final VoidCallback? onRetry;

  @override
  State<ClassSelectScreen> createState() => _ClassSelectScreenState();
}

class _ClassSelectScreenState extends State<ClassSelectScreen> {
  Set<String>? _selected;

  Set<String> _current(ClassSelectData d) => _selected ?? d.selectedIds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.onBack == null ? null : AppTopBar.back(title: '', onBack: widget.onBack!),
      body: SafeArea(
        child: ViewStateBuilder<ClassSelectData>(
          state: widget.state,
          onRetry: widget.onRetry,
          builder: (context, d) {
            final selected = _current(d);
            final all = selected.length == d.classes.length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s16, AppSpacing.s20, AppSpacing.s24),
                    children: [
                      Text('${d.teacherName} 선생님, 환영해요!\n담당하는 반을 골라 주세요', style: AppText.title20),
                      Gap.h(AppSpacing.s24),
                      Row(
                        children: [
                          Text('반 선택', style: AppText.body14.bold),
                          Gap.w(AppSpacing.s6),
                          Text('${selected.length}/${d.classes.length}',
                              style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => setState(() => _selected = all ? {} : {for (final c in d.classes) c.id}),
                            child: Text(all ? '전체 해제' : '전체 선택',
                                style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                          ),
                        ],
                      ),
                      Gap.h(AppSpacing.s12),
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: AppSpacing.s8,
                        crossAxisSpacing: AppSpacing.s8,
                        childAspectRatio: 2.6,
                        children: [
                          for (final c in d.classes)
                            _ClassChip(
                              label: c.label,
                              selected: selected.contains(c.id),
                              onTap: () => setState(() {
                                final next = {...selected};
                                if (!next.remove(c.id)) next.add(c.id);
                                _selected = next;
                              }),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s16),
                  child: AppButton(
                    label: selected.isEmpty ? '반을 선택해 주세요' : '${selected.length}개 반 저장',
                    expanded: true,
                    onPressed: selected.isEmpty || widget.saving ? null : () => widget.onSave(selected),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ClassChip extends StatelessWidget {
  const _ClassChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.surfaceSubtle : AppColors.background,
        borderRadius: AppRadius.all(AppRadius.r6),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.all(AppRadius.r6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
            child: Row(
              spacing: AppSpacing.s6,
              children: [
                AppCheckbox(value: selected, onChanged: (_) => onTap()),
                Flexible(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: selected ? AppText.caption12.bold : AppText.caption12.copyWith(color: AppColors.textSecondary)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
