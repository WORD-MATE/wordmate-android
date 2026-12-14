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

/// Figma `App/Learning/Feedback/Correct|Incorrect` — 채점 결과 문구.
///
/// 원형 표시 20(정답: 진한 연두에 체크, 오답: 오류색에 ✕) · 제목(Body 14 Bold, 오답은 오류색) ·
/// 아래 예문이나 정답(Body 13, 보조문자, 왼쪽 28 들여쓰기).
class AppFeedbackMessage extends StatelessWidget {
  const AppFeedbackMessage({super.key, required this.correct, required this.title, this.detail});

  final bool correct;

  /// 예: `정답이에요`, `아쉬워요, 오답노트에 담았어요`.
  final String title;

  /// 예: `Animals adapt to their environment.`
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s2,
        children: [
          Row(
            spacing: AppSpacing.s8,
            children: [
              AppResultMark(correct: correct),
              Expanded(
                child: Text(title, style: AppText.body14.bold.copyWith(color: correct ? AppColors.textPrimary : AppColors.error)),
              ),
            ],
          ),
          if (detail != null)
            Padding(
              padding: const EdgeInsets.only(left: 28),
              child: Text(detail!, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

/// 맞음/틀림 원형 표시 — 지름 20. 맞음은 진한 연두 바탕 흰 체크, 틀림은 오류색 바탕 흰 ✕.
class AppResultMark extends StatelessWidget {
  const AppResultMark({super.key, required this.correct, this.size = 20});

  final bool correct;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: correct ? '맞음' : '틀림',
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: correct ? Palette.lime02 : AppColors.error),
        child: AppIcon(correct ? AppIcons.check : AppIcons.close, size: size * 0.6, color: Palette.gray01),
      ),
    );
  }
}

/// Figma `App/Learning/Feedback-panel/Correct|Incorrect` — 채점 결과와 `다음` 버튼.
///
/// [AppFeedbackMessage] 아래 간격 16을 두고 가로를 채우는 대표색 버튼.
class AppFeedbackPanel extends StatelessWidget {
  const AppFeedbackPanel({
    super.key,
    required this.correct,
    required this.message,
    required this.onNext,
    this.detail,
    this.nextLabel = '다음',
  });

  final bool correct;

  /// 예: 정답일 때 `정답이에요`, 오답일 때 `아쉬워요, 오답노트에 담았어요`.
  final String message;

  /// 예문이나 정답 안내.
  final String? detail;

  final VoidCallback onNext;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s16,
      children: [
        AppFeedbackMessage(correct: correct, title: message, detail: detail),
        AppButton(label: nextLabel, expanded: true, onPressed: onNext),
      ],
    );
  }
}

/// Figma `App/Learning/Explanation` — 오답 해설 상자.
///
/// 반경 6 · 안쪽 14. 오답은 연한 빨강 바탕(빨강 01 18%)에 오류색 제목, 정답은 연한 연두 바탕.
/// 제목 Caption 12 Bold, 본문 Body 13.
class AppExplanation extends StatelessWidget {
  const AppExplanation({super.key, required this.title, required this.body, this.correct = false});

  /// 예: `오답이에요`.
  final String title;

  /// 예: `여기서 shape는 동사로 "형성하다, 만들어 가다"라는 뜻이에요.`
  final String body;

  final bool correct;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.s14),
      decoration: BoxDecoration(
        color: correct ? PaletteAlpha.lime02A18 : PaletteAlpha.red01A18,
        borderRadius: AppRadius.all(AppRadius.r6),
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s4,
          children: [
            Text(title, style: AppText.caption12.bold.copyWith(color: correct ? Palette.lime02 : AppColors.error)),
            Text(body, style: AppText.body13),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Learning/Know-buttons` — 카드 학습의 `몰라요` · `알아요`.
///
/// 같은 너비 두 칸, 간격 8, [AppButton] Large (보조 · 대표색).
class AppKnowButtons extends StatelessWidget {
  const AppKnowButtons({super.key, required this.onUnknown, required this.onKnown, this.unknownLabel = '몰라요', this.knownLabel = '알아요'});

  final VoidCallback onUnknown;
  final VoidCallback onKnown;
  final String unknownLabel;
  final String knownLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        Expanded(
          child: AppButton(label: unknownLabel, variant: AppButtonVariant.secondary, expanded: true, onPressed: onUnknown),
        ),
        Expanded(child: AppButton(label: knownLabel, expanded: true, onPressed: onKnown)),
      ],
    );
  }
}
