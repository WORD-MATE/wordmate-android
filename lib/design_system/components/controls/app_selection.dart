import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

const _duration = Duration(milliseconds: 150);

/// Figma `Wordmate/Controls/Checkbox` — 지름 22 원형, 테두리 1.5.
///
/// 꺼짐은 입력테두리, 켜짐은 대표색 배경에 체크 표시.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      enabled: onChanged != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: _SelectionMark(selected: value),
      ),
    );
  }
}

/// 체크박스·라디오가 함께 쓰는 원형 표시.
class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: _duration,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.primary : Colors.transparent,
        border: Border.all(color: selected ? Palette.lime01 : AppColors.borderInput, width: 1.5),
      ),
      child: selected ? const AppIcon(AppIcons.check, color: AppColors.onPrimary) : null,
    );
  }
}

/// Figma `Wordmate/Controls/Switch` — 44×26, 손잡이 20.
class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: _duration,
          width: 44,
          height: 26,
          padding: const EdgeInsets.all(AppSpacing.s3),
          decoration: BoxDecoration(
            color: value ? AppColors.primary : AppColors.surfaceDisabled,
            borderRadius: AppRadius.all(AppRadius.r13),
          ),
          child: AnimatedAlign(
            duration: _duration,
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Wordmate/Controls/Radio` — 선택지 한 줄.
///
/// 카드배경 위 Body 14 SemiBold, 선택되면 배경이 진해지고 체크 표시가 나온다.
class AppRadioTile<T> extends StatelessWidget {
  const AppRadioTile({
    super.key,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.label,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final String label;

  bool get _selected => value == groupValue;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: _selected,
      enabled: onChanged != null,
      child: Material(
        color: _selected ? AppColors.surfaceDisabled : AppColors.surface,
        borderRadius: AppRadius.all(AppRadius.r6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onChanged == null ? null : () => onChanged!(value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14, vertical: AppSpacing.s12),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  _SelectionMark(selected: _selected),
                  Expanded(child: Text(label, style: AppText.body14.semiBold.copyWith(letterSpacing: 0))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
