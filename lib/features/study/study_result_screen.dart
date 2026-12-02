import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'study_models.dart';

/// Figma App-학생 `종료` — 정답률, 정답·오답·획득 XP, 다음 동작, 푼 단어 목록.
class StudyResultScreen extends StatefulWidget {
  const StudyResultScreen({
    super.key,
    required this.state,
    required this.onClose,
    required this.onRetryWrong,
    required this.onRestart,
    required this.onHome,
    required this.onWrongNotes,
    this.onRetry,
  });

  final ViewState<StudyResult> state;
  final VoidCallback onClose;
  final VoidCallback onRetryWrong;
  final VoidCallback onRestart;
  final VoidCallback onHome;
  final VoidCallback onWrongNotes;
  final VoidCallback? onRetry;

  @override
  State<StudyResultScreen> createState() => _StudyResultScreenState();
}

class _StudyResultScreenState extends State<StudyResultScreen> {
  bool _wrongOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.close(onClose: widget.onClose),
      body: ViewStateBuilder<StudyResult>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, r) {
          final words = _wrongOnly ? r.words.where((w) => !w.correct).toList() : r.words;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
            children: [
              Text(r.contextLabel, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
              Gap.h(AppSpacing.s4),
              Text(resultHeadline(r.accuracy), style: AppText.title22),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${r.accuracy}', style: AppText.display96.copyWith(height: 1.1)),
                  TextSpan(text: ' %', style: AppText.title22.copyWith(color: AppColors.textSecondary)),
                ]),
                semanticsLabel: '정답률 ${r.accuracy}퍼센트',
              ),
              Gap.h(AppSpacing.s12),
              AppStatGroup(items: [
                AppStatItem(label: '정답', value: '${r.correctCount}'),
                AppStatItem(label: '오답', value: '${r.wrongCount}', valueColor: r.wrongCount > 0 ? AppColors.error : null),
                AppStatItem(label: '획득 XP', value: '+${r.xpGained}'),
              ]),
              Gap.h(AppSpacing.s16),
              if (r.wrongCount > 0) ...[
                AppButton(label: '틀린 단어만 풀기', expanded: true, onPressed: widget.onRetryWrong),
                Gap.h(AppSpacing.s8),
              ],
              AppButton(label: '다시 풀기', variant: AppButtonVariant.secondary, expanded: true, onPressed: widget.onRestart),
              Gap.h(AppSpacing.s8),
              Gap.h(AppSpacing.s8),
              Center(
                child: AppChipButton(label: '홈으로', variant: AppChipButtonVariant.plain, size: AppChipButtonSize.large, onPressed: widget.onHome),
              ),
              if (r.wrongCount > 0)
                Center(
                  child: AppChipButton(
                    label: '틀린 ${r.wrongCount}개는 오답노트에 담겼어요',
                    variant: AppChipButtonVariant.plain,
                    icon: AppIcons.chevronRight,
                    onPressed: widget.onWrongNotes,
                  ),
                ),
              Gap.h(AppSpacing.s24),
              Row(
                children: [
                  Expanded(child: Text('푼 단어 ${r.words.length}', style: AppText.body15.bold)),
                  Text('틀린 단어만', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                  Gap.w(AppSpacing.s8),
                  AppSwitch(value: _wrongOnly, semanticLabel: '틀린 단어만', onChanged: (v) => setState(() => _wrongOnly = v)),
                ],
              ),
              for (final w in words) AppResultWordRow(term: w.term, meaning: w.meaning, correct: w.correct),
            ],
          );
        },
      ),
    );
  }
}

/// 정답률에 맞는 결과 제목.
String resultHeadline(int accuracy) => switch (accuracy) {
      >= 90 => '완벽해요!',
      >= 70 => '잘했어요',
      _ => '조금만 더 하면 돼요',
    };
