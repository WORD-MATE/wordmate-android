import 'package:flutter/material.dart';

import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

const _duration = Duration(milliseconds: 150);

/// Figma `App/Controls/Segmented-tab` — 둘 이상 중 하나를 고르는 탭.
///
/// 선택된 칸: 높이 32 · 반경 4 · 흰 배경 · 그림자 0 1 2 / 25% · Body 13 Bold.
class AppSegmentedTab extends StatelessWidget {
  const AppSegmentedTab({super.key, required this.labels, required this.selectedIndex, required this.onChanged});

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(child: _Segment(label: labels[i], selected: i == selectedIndex, onTap: () => onChanged(i))),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: _duration,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.background : Colors.transparent,
            borderRadius: AppRadius.all(AppRadius.r4),
            boxShadow: selected ? const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 1), blurRadius: 0.87)] : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body13.bold.copyWith(
              letterSpacing: 0,
              color: selected ? AppColors.textPrimary : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `App/Controls/Word-filter`의 칩 하나 — 높이 34 · 반경 4 · 좌우 12 · 간격 6.
///
/// 선택: 기본문자 배경 + 흰 글자. 기본: 보조배경 + 보조문자.
/// [count]가 있으면 이름 옆에 개수를 Body 13 Medium으로 붙인다.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({super.key, required this.label, required this.selected, required this.onTap, this.count, this.leading});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Palette.gray01 : AppColors.textSecondary;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.textPrimary : AppColors.surfaceSubtle,
        borderRadius: AppRadius.all(AppRadius.r4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: IconTheme.merge(
              data: IconThemeData(color: fg, size: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s6,
                children: [
                  ?leading,
                  Text(label, style: AppText.body13.semiBold.copyWith(letterSpacing: 0, color: fg)),
                  if (count != null)
                    Text(
                      '$count',
                      style: AppText.body13.medium.copyWith(
                        letterSpacing: 0,
                        color: selected ? Palette.gray01 : AppColors.textTertiary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 가로로 스크롤되는 [AppFilterChip] 목록 (Figma `Word-filter`).
class AppFilterChipBar extends StatelessWidget {
  const AppFilterChipBar({super.key, required this.children, this.padding = EdgeInsets.zero});

  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(spacing: AppSpacing.s6, children: children),
    );
  }
}
