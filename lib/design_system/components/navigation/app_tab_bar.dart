import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/typography.dart';

/// 하단 탭 하나.
@immutable
class AppTabItem {
  const AppTabItem({required this.icon, required this.label});

  final AppIconData icon;
  final String label;
}

/// Figma `App/Navigation/Tab-bar` — 높이 64, 흰 배경, 위 테두리 1px.
///
/// 아이콘 23 · 간격 3 · Caption 11 SemiBold. 선택된 탭은 기본문자, 나머지는 흐린문자.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.items, required this.currentIndex, required this.onTap});

  /// 앱 기본 탭: 홈 · 단어팩 · 대결 · 랭킹 · 마이.
  static const defaultItems = [
    AppTabItem(icon: AppIconData(Icons.home_rounded, 23), label: '홈'),
    AppTabItem(icon: AppIconData(Icons.view_agenda_rounded, 23), label: '단어팩'),
    AppTabItem(icon: AppIconData(Icons.sports_esports_rounded, 23), label: '대결'),
    AppTabItem(icon: AppIconData(Icons.emoji_events_rounded, 23), label: '랭킹'),
    AppTabItem(icon: AppIconData(Icons.person_rounded, 23), label: '마이'),
  ];

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(child: _TabButton(item: items[i], selected: i == currentIndex, onTap: () => onTap(i))),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.item, required this.selected, required this.onTap});

  final AppTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.textPrimary : AppColors.textTertiary;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 3,
          children: [
            AppIcon(item.icon, color: color),
            Text(item.label, style: AppText.caption11.semiBold.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
