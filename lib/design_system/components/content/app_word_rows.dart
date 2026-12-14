import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';
import 'app_card.dart';
import 'app_learning.dart';

/// Figma `App/Cards/Word-pack` — 단어팩 카드.
///
/// 단어 수 꼬리표 · 제목(16 ExtraBold) · 설명 · 진행 막대와 퍼센트.
class AppWordPackCard extends StatelessWidget {
  const AppWordPackCard({
    super.key,
    required this.title,
    required this.wordCount,
    required this.progress,
    this.description,
    this.shared = false,
    this.onTap,
  });

  final String title;
  final String? description;
  final int wordCount;

  /// 0~1. 1이면 완료 표시(Figma `Word-pack-complete`).
  final double progress;

  /// 내 단어팩을 공유 중이면 `공유 중` 꼬리표.
  final bool shared;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final done = progress >= 1;
    final percent = (progress.clamp(0.0, 1.0) * 100).round();
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Row(
            spacing: AppSpacing.s4,
            children: [
              AppTag('$wordCount단어'),
              if (shared) const AppTag('공유 중', background: AppColors.primary, foreground: AppColors.onPrimary),
              if (done)
                const AppTag('완료', leading: AppIcon(AppIcons.completed), background: AppColors.primary, foreground: AppColors.onPrimary),
            ],
          ),
          Gap.h(AppSpacing.s4),
          Text(title, style: AppText.title16.extraBold.copyWith(letterSpacing: -0.32), maxLines: 2, overflow: TextOverflow.ellipsis),
          if (description != null)
            Text(description!, style: AppText.body13.copyWith(color: AppColors.textTertiary), maxLines: 1, overflow: TextOverflow.ellipsis),
          Gap.h(AppSpacing.s8),
          Row(
            spacing: AppSpacing.s10,
            children: [
              Expanded(child: AppProgressBar(value: progress)),
              Text('$percent%', style: AppText.caption12.semiBold.copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Figma `App/Lists/Vocabulary-row` (+ `-hidden`) — 단어 목록 한 줄.
///
/// 위아래 14 · 간격 14 · 아래 테두리. 단어 17 Bold(자간 -0.17), 뜻 Body 15.
/// [meaningHidden]이면 뜻을 가리고 눌러서 보게 한다.
class AppVocabularyRow extends StatelessWidget {
  const AppVocabularyRow({
    super.key,
    required this.term,
    required this.meaning,
    this.status,
    this.starred = false,
    this.meaningHidden = false,
    this.onSpeak,
    this.onToggleStar,
    this.onRevealMeaning,
    this.onEdit,
    this.onDelete,
  });

  final String term;
  final String meaning;

  /// 예: `새 단어`, `학습 중`, `암기 완료`.
  final String? status;

  final bool starred;
  final bool meaningHidden;
  final VoidCallback? onSpeak;
  final VoidCallback? onToggleStar;
  final VoidCallback? onRevealMeaning;

  /// 내 단어팩에서만: 단어 수정·삭제 버튼.
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: Row(
        spacing: AppSpacing.s14,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                if (status != null) ...[AppTag(status!), Gap.h(AppSpacing.s4)],
                Text(term, style: AppText.title17.copyWith(letterSpacing: -0.17)),
                if (meaningHidden)
                  Semantics(
                    button: true,
                    label: '뜻 보기',
                    child: GestureDetector(
                      onTap: onRevealMeaning,
                      child: Container(
                        height: 22,
                        width: 120,
                        decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r4)),
                      ),
                    ),
                  )
                else
                  Text(meaning, style: AppText.body15.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (onSpeak != null) AppIconButton(icon: AppIcons.volume, tooltip: '$term 발음 듣기', onPressed: onSpeak),
          if (onToggleStar != null)
            AppIconButton(
              icon: starred ? AppIcons.starFilled : AppIcons.starOutline,
              tooltip: starred ? '즐겨찾기 해제' : '즐겨찾기',
              color: starred ? AppColors.favorite : AppColors.textTertiary,
              onPressed: onToggleStar,
            ),
          if (onEdit != null) AppIconButton(icon: AppIcons.edit, tooltip: '$term 수정', color: AppColors.textSecondary, onPressed: onEdit),
          if (onDelete != null) AppIconButton(icon: AppIcons.delete, tooltip: '$term 삭제', color: AppColors.textSecondary, onPressed: onDelete),
        ],
      ),
    );
  }
}

/// Figma `App/Lists/Result-word-row/Correct|Incorrect` (+ `Incorrect-summary`) — 학습·대결 결과의 단어 한 줄.
///
/// 위아래 12 · 간격 12 · 아래 테두리. 맞음/틀림 원형 표시 20, 단어 Body 15 Bold, 뜻 Caption 12(보조문자),
/// [example]이 있으면 예문 Caption 12(흐린문자).
class AppResultWordRow extends StatelessWidget {
  const AppResultWordRow({super.key, required this.term, required this.meaning, required this.correct, this.example});

  final String term;
  final String meaning;
  final bool correct;
  final String? example;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Padding(padding: const EdgeInsets.only(top: AppSpacing.s2), child: AppResultMark(correct: correct)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(term, style: AppText.body15.bold),
                  Text(meaning, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                  if (example != null) Text(example!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
