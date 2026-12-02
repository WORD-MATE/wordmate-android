import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// 화면 본문의 기본 좌우 여백(20).
const screenPadding = EdgeInsets.symmetric(horizontal: AppSpacing.s20);

/// 제목([AppSectionHeader])과 내용을 묶은 화면 구획. 위 28, 제목과 내용 사이 12.
class ScreenSection extends StatelessWidget {
  const ScreenSection({super.key, required this.title, required this.child, this.actionLabel, this.onAction});

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.s28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          AppSectionHeader(title: title, actionLabel: actionLabel, onAction: onAction),
          child,
        ],
      ),
    );
  }
}
