import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';

/// [AppAnswerOption]의 상태.
enum AppAnswerState {
  /// 아직 고르지 않음.
  idle,

  /// 사용자가 고른 보기 (채점 전).
  selected,

  /// 정답으로 표시.
  correct,

  /// 고른 오답으로 표시.
  incorrect,

  /// 채점 뒤 나머지 보기.
  dimmed,
}

/// Figma `App/Learning/Answer-option` — 4지선다 보기 한 칸.
///
/// 최소 높이 56 · 반경 6 · 테두리 1.5 · 안쪽 12/16/12/18 · 간격 12.
class AppAnswerOption extends StatelessWidget {
  const AppAnswerOption({super.key, required this.index, required this.label, required this.state, this.onTap});

  /// 화면에 보이는 번호(1부터).
  final int index;
  final String label;
  final AppAnswerState state;
  final VoidCallback? onTap;

  ({Color background, Color border, Color foreground}) get _colors => switch (state) {
        AppAnswerState.idle => (background: AppColors.background, border: AppColors.border, foreground: AppColors.textPrimary),
        AppAnswerState.selected => (background: AppColors.background, border: AppColors.textPrimary, foreground: AppColors.textPrimary),
        AppAnswerState.correct => (background: PaletteAlpha.lime02A18, border: Palette.lime02, foreground: AppColors.textPrimary),
        AppAnswerState.incorrect => (background: PaletteAlpha.red01A18, border: AppColors.error, foreground: AppColors.error),
        AppAnswerState.dimmed => (background: AppColors.surfaceDisabled, border: Colors.transparent, foreground: AppColors.textTertiary),
      };

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final trailing = switch (state) {
      AppAnswerState.correct => const AppIcon(AppIcons.check, size: 18, color: Palette.lime02),
      AppAnswerState.incorrect => const AppIcon(AppIcons.close, size: 18, color: AppColors.error),
      _ => null,
    };
    return Semantics(
      button: true,
      selected: state == AppAnswerState.selected,
      label: '$index번 $label',
      excludeSemantics: true,
      child: Material(
        color: c.background,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.all(AppRadius.r6),
          side: BorderSide(color: c.border, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.s18, AppSpacing.s12, AppSpacing.s16, AppSpacing.s12),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  SizedBox(
                    width: 14,
                    child: Text('$index', style: AppText.body13.bold.copyWith(color: AppColors.textTertiary)),
                  ),
                  Expanded(child: Text(label, style: AppText.body15.semiBold.copyWith(color: c.foreground))),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `App/Learning/Question-card` — 안내 문구 · 큰 단어 · 발음 버튼 · 보조 설명.
///
/// 단어 줄은 왼쪽 40을 비워 발음 버튼과 좌우 균형을 맞춘다.
class AppQuestionCard extends StatelessWidget {
  const AppQuestionCard({super.key, required this.instruction, required this.prompt, this.hint, this.onSpeak});

  /// 예: `알맞은 뜻을 고르세요`.
  final String instruction;

  /// 크게 보여 줄 단어나 뜻.
  final String prompt;

  /// 예: `파생어 flexibility`.
  final String? hint;

  final VoidCallback? onSpeak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s16),
      child: Column(
        spacing: AppSpacing.s12,
        children: [
          Text(instruction, style: AppText.body13.semiBold.copyWith(color: AppColors.textTertiary)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.s4,
            children: [
              if (onSpeak != null) const SizedBox(width: 40),
              Flexible(
                child: Text(prompt, textAlign: TextAlign.center, style: AppText.heading32, semanticsLabel: prompt),
              ),
              if (onSpeak != null) AppIconButton(icon: AppIcons.volume, tooltip: '발음 듣기', onPressed: onSpeak),
            ],
          ),
          if (hint != null) Text(hint!, style: AppText.body14.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Figma `App/Learning/Feedback-panel/Correct|Incorrect` — 채점 결과와 `다음` 버튼.
class AppFeedbackPanel extends StatelessWidget {
  const AppFeedbackPanel({super.key, required this.correct, required this.message, required this.onNext, this.nextLabel = '다음'});

  final bool correct;

  /// 예: 정답일 때 `정답이에요!`, 오답일 때 정답 안내.
  final String message;

  final VoidCallback onNext;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final accent = correct ? Palette.lime02 : AppColors.error;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.s16),
        decoration: BoxDecoration(
          color: correct ? PaletteAlpha.lime02A18 : PaletteAlpha.red01A18,
          borderRadius: AppRadius.all(AppRadius.r8),
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            AppIcon(correct ? AppIcons.check : AppIcons.close, size: 22, color: accent),
            Expanded(child: Text(message, style: AppText.body15.bold.copyWith(color: correct ? AppColors.textPrimary : accent))),
            AppButton(label: nextLabel, size: AppButtonSize.small, onPressed: onNext),
          ],
        ),
      ),
    );
  }
}
