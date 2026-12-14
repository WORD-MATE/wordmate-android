import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'study_models.dart';

/// Figma App-학생 `4지선다` · `4지선다 맞음` · `4지선다 틀림` · `직접 입력` · `직접 입력 틀림`.
///
/// 문항([question])과 채점 결과([feedback])를 받아 그린다. 보기를 고르거나 `확인`을 누르면
/// [onAnswerChoice] · [onAnswerText]로 알리고, 채점 결과가 오면 아래에 피드백과 `다음`을 보여 준다.
class StudyQuizScreen extends StatefulWidget {
  const StudyQuizScreen({
    super.key,
    required this.question,
    required this.onClose,
    required this.onNext,
    this.feedback,
    this.onAnswerChoice,
    this.onAnswerText,
    this.onSpeak,
    this.submitting = false,
    this.onRetry,
  });

  final ViewState<StudyQuestion> question;
  final AnswerFeedback? feedback;
  final VoidCallback onClose;
  final VoidCallback onNext;
  final ValueChanged<int>? onAnswerChoice;
  final ValueChanged<String>? onAnswerText;
  final VoidCallback? onSpeak;

  /// 답을 보내는 중이면 다시 고르지 못하게 막는다.
  final bool submitting;
  final VoidCallback? onRetry;

  @override
  State<StudyQuizScreen> createState() => _StudyQuizScreenState();
}

class _StudyQuizScreenState extends State<StudyQuizScreen> {
  final _input = TextEditingController();
  int? _picked;

  @override
  void didUpdateWidget(StudyQuizScreen old) {
    super.didUpdateWidget(old);
    final prev = old.question.dataOrNull, next = widget.question.dataOrNull;
    if (next != null && prev?.number != next.number) {
      _input.clear();
      _picked = null;
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question.dataOrNull;
    final fb = widget.feedback;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onClose();
      },
      child: Scaffold(
        appBar: AppStudyProgressBar(current: q?.number ?? 0, total: q?.total ?? 0, onClose: widget.onClose),
        body: ViewStateBuilder<StudyQuestion>(
          state: widget.question,
          onRetry: widget.onRetry,
          builder: (context, q) => ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              Text(q.contextLabel, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
              Gap.h(AppSpacing.s16),
              AppQuestionCard(instruction: q.instruction, prompt: q.prompt, hint: q.hint, onSpeak: widget.onSpeak),
              Gap.h(AppSpacing.s12),
              if (q.choices.isNotEmpty)
                for (var i = 0; i < q.choices.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: AppAnswerOption(
                      index: i + 1,
                      label: q.choices[i],
                      state: _choiceState(i, fb),
                      onTap: fb != null || widget.submitting
                          ? null
                          : () {
                              setState(() => _picked = i);
                              widget.onAnswerChoice?.call(i);
                            },
                    ),
                  )
              else ...[
                _TypingField(controller: _input, wrong: fb != null && !fb.correct, enabled: fb == null && !widget.submitting, onChanged: () => setState(() {})),
                if (fb != null && !fb.correct) ...[
                  Gap.h(AppSpacing.s8),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: '정답 ', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                    TextSpan(text: fb.correctAnswer, style: AppText.caption12.bold),
                  ])),
                ],
              ],
            ],
          ),
        ),
        bottomNavigationBar: q == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s12),
                  child: fb != null
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.s12,
                          children: [
                            AppFeedbackMessage(
                              correct: fb.correct,
                              title: fb.correct ? '정답이에요' : '아쉬워요, 오답노트에 담았어요',
                              detail: fb.example,
                            ),
                            AppButton(label: q.number >= q.total ? '결과 보기' : '다음', expanded: true, onPressed: widget.onNext),
                          ],
                        )
                      : q.choices.isEmpty
                          ? AppButton(
                              label: '확인',
                              expanded: true,
                              onPressed: _input.text.trim().isEmpty || widget.submitting
                                  ? null
                                  : () => widget.onAnswerText?.call(_input.text.trim()),
                            )
                          : const SizedBox.shrink(),
                ),
              ),
      ),
    );
  }

  AppAnswerState _choiceState(int i, AnswerFeedback? fb) {
    if (fb == null) return _picked == i ? AppAnswerState.selected : AppAnswerState.idle;
    if (i == fb.correctIndex) return AppAnswerState.correct;
    if (i == fb.selectedIndex) return AppAnswerState.incorrect;
    return AppAnswerState.dimmed;
  }
}

/// 직접 입력 칸 — 높이 52 · 보조배경, 틀리면 빨간 테두리.
class _TypingField extends StatelessWidget {
  const _TypingField({required this.controller, required this.wrong, required this.enabled, required this.onChanged});

  final TextEditingController controller;
  final bool wrong;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: AppRadius.all(AppRadius.r6),
      borderSide: wrong ? const BorderSide(color: AppColors.error) : BorderSide.none,
    );
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: true,
      onChanged: (_) => onChanged(),
      style: AppText.title17.copyWith(color: wrong ? AppColors.error : AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: '뜻을 입력하세요',
        hintStyle: AppText.title17.copyWith(color: AppColors.textTertiary, fontWeight: FontWeight.w500),
        filled: true,
        fillColor: AppColors.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
        border: border,
        enabledBorder: border,
        disabledBorder: border,
        focusedBorder: border,
      ),
    );
  }
}

/// Figma `중간에 나가려할때 바텀시트`. 그만하면 true.
Future<bool> showStudyQuitSheet(BuildContext context, {required int answered}) {
  return showAppConfirmSheet(
    context,
    title: '학습을 멈출까요?',
    message: '지금까지 푼 $answered문항은 저장돼요.\n홈의 이어서 학습에서 다시 시작할 수 있어요.',
    confirmLabel: '그만하기',
    cancelLabel: '이어하기',
  );
}
