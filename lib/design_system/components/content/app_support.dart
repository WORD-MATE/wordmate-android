import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';

/// Figma `App/Support/FAQ-item` — 누르면 답이 펼쳐지는 자주 묻는 질문.
///
/// 위 테두리 · 위아래 14. `Q`(Body 14 ExtraBold, 흐린문자) · 질문(Body 14 SemiBold) · `⌄`.
/// 답은 Body 13(보조문자), 왼쪽 22 들여쓰기.
class AppFaqItem extends StatefulWidget {
  const AppFaqItem({super.key, required this.question, required this.answer, this.initiallyExpanded = false});

  final String question;
  final String answer;
  final bool initiallyExpanded;

  @override
  State<AppFaqItem> createState() => _AppFaqItemState();
}

class _AppFaqItemState extends State<AppFaqItem> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _expanded,
            child: InkWell(
              onTap: () => setState(() => _expanded = !_expanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
                child: Row(
                  spacing: AppSpacing.s8,
                  children: [
                    ExcludeSemantics(
                      child: SizedBox(
                        width: 14,
                        child: Text('Q', style: AppText.body14.extraBold.copyWith(color: AppColors.textTertiary)),
                      ),
                    ),
                    Expanded(child: Text(widget.question, style: AppText.body14.semiBold)),
                    AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 150),
                      child: const AppIcon(AppIcons.chevronDown, color: AppColors.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(left: 22, bottom: AppSpacing.s14),
              child: Text(widget.answer, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

/// Figma `App/Support/Terms-section` — 약관·안내 문서의 소제목과 본문.
///
/// 제목 Body 14 Bold, 본문 Body 13(보조문자), 간격 8.
class AppTermsSection extends StatelessWidget {
  const AppTermsSection({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        Semantics(header: true, child: Text(title, style: AppText.body14.bold)),
        Text(body, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
