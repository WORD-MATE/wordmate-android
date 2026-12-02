import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'battle_models.dart';

/// Figma App-학생 `실제 대결 페이지` · `틀림`.
///
/// 위 문항·남은 시간·점수, 현재 순위, 문제, 보기 4개, 리액션. 고른 뒤에는 바꿀 수 없다.
class BattlePlayScreen extends StatefulWidget {
  const BattlePlayScreen({
    super.key,
    required this.question,
    required this.onAnswer,
    required this.onReact,
    required this.onLeave,
    this.result,
  });

  final ViewState<BattleQuestion> question;
  final BattleAnswerResult? result;
  final ValueChanged<int> onAnswer;
  final ValueChanged<String> onReact;

  /// 뒤로 가기를 눌렀을 때. 보통 나가기 확인 시트를 띄운다.
  final VoidCallback onLeave;

  @override
  State<BattlePlayScreen> createState() => _BattlePlayScreenState();
}

class _BattlePlayScreenState extends State<BattlePlayScreen> {
  int? _picked;

  @override
  void didUpdateWidget(BattlePlayScreen old) {
    super.didUpdateWidget(old);
    if (old.question.dataOrNull?.number != widget.question.dataOrNull?.number) _picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question.dataOrNull;
    final r = widget.result;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onLeave();
      },
      child: Scaffold(
        appBar: q == null
            ? null
            : AppBattleProgressBar(
                question: q.number,
                total: q.total,
                timeLeft: q.timeLimit == 0 ? 0 : q.secondsLeft / q.timeLimit,
                score: q.myScore,
              ),
        body: ViewStateBuilder<BattleQuestion>(
          state: widget.question,
          builder: (context, q) => ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
            children: [
              AppBattleStatusBar(rank: q.myRank, score: q.myScore),
              Gap.h(AppSpacing.s16),
              AppQuestionCard(instruction: q.instruction, prompt: q.prompt),
              Gap.h(AppSpacing.s12),
              for (var i = 0; i < q.choices.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                  child: AppAnswerOption(
                    index: i + 1,
                    label: q.choices[i],
                    state: r == null
                        ? (_picked == i ? AppAnswerState.selected : AppAnswerState.idle)
                        : i == r.correctIndex
                        ? AppAnswerState.correct
                        : i == r.selectedIndex
                        ? AppAnswerState.incorrect
                        : AppAnswerState.dimmed,
                    onTap: _picked != null || r != null
                        ? null
                        : () {
                            setState(() => _picked = i);
                            widget.onAnswer(i);
                          },
                  ),
                ),
              Gap.h(AppSpacing.s8),
              Text(
                r == null ? '정답을 고르세요. 고른 뒤에는 바꿀 수 없어요.' : (r.correct ? '정답이에요!' : '아쉬워요, 오답이에요'),
                textAlign: TextAlign.center,
                style: AppText.caption12.copyWith(color: AppColors.textSecondary),
              ),
              Gap.h(AppSpacing.s16),
              Center(child: AppReactionBar(onReact: widget.onReact)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 대결 중 나가기 확인. 나가면 true.
Future<bool> showLeaveBattleSheet(BuildContext context) {
  return showAppConfirmSheet(
    context,
    title: '대결에서 나갈까요?',
    message: '남은 문항은 0점으로 처리되고 기록에는 이탈로 남아요.',
    confirmLabel: '나가기',
    cancelLabel: '계속하기',
    destructive: true,
  );
}

/// Figma App-학생 `결과` — 순위 제목, 시상대, 내 점수·정답·XP, 결과 공유, 전체 순위(신고), 틀린 단어.
class BattleResultScreen extends StatelessWidget {
  const BattleResultScreen({
    super.key,
    required this.state,
    required this.onClose,
    required this.onShare,
    required this.onReport,
    required this.onWrongWords,
    this.onRetry,
  });

  final ViewState<BattleResult> state;
  final VoidCallback onClose;
  final VoidCallback onShare;
  final ValueChanged<BattleRanking> onReport;
  final VoidCallback onWrongWords;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.close(title: '대결 결과', onClose: onClose),
      body: ViewStateBuilder<BattleResult>(
        state: state,
        onRetry: onRetry,
        builder: (context, r) {
          AppPodiumColumn? column(int rank) {
            final p = r.rankings.where((e) => e.rank == rank).firstOrNull;
            return p == null ? null : AppPodiumColumn(rank: rank, name: p.name, score: formatThousands(p.score));
          }

          final first = column(1);
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              Text(r.myRank == 1 ? '1위! 축하해요' : '${r.myRank}위로 마쳤어요', style: AppText.title22),
              Gap.h(AppSpacing.s16),
              if (first != null) AppPodium(first: first, second: column(2), third: column(3)),
              Gap.h(AppSpacing.s16),
              AppStatGroup(
                items: [
                  AppStatItem(label: '내 점수', value: formatThousands(r.myScore)),
                  AppStatItem(label: '정답', value: '${r.myCorrect}', unit: '/${r.total}'),
                  AppStatItem(label: '획득 XP', value: '+${r.xpGained}'),
                ],
              ),
              Gap.h(AppSpacing.s8),
              Center(
                child: AppChipButton(
                  label: '결과 공유하기',
                  icon: AppIcons.share,
                  variant: AppChipButtonVariant.plain,
                  size: AppChipButtonSize.large,
                  onPressed: onShare,
                ),
              ),
              Gap.h(AppSpacing.s16),
              Text('전체 순위', style: AppText.body15.bold),
              Gap.h(AppSpacing.s8),
              for (final p in r.rankings)
                AppBattleResultRow(
                  rank: p.rank,
                  name: p.name,
                  correctCount: p.correctCount,
                  score: p.score,
                  isMe: p.isMe,
                  onReport: p.isMe ? null : () => onReport(p),
                ),
              if (r.wrongWords.isNotEmpty) ...[
                Gap.h(AppSpacing.s16),
                AppCard(
                  onTap: onWrongWords,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
                  child: Row(
                    spacing: AppSpacing.s8,
                    children: [
                      const AppResultMark(correct: false),
                      Expanded(child: Text('틀린 단어', style: AppText.body14.bold)),
                      Text('${r.wrongWords.length}개', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                      const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Figma App-학생 `틀린 단어` — 이번 대결에서 틀린 단어와 `오답노트로 가기`.
class BattleWrongWordsScreen extends StatelessWidget {
  const BattleWrongWordsScreen({super.key, required this.words, required this.onBack, required this.onWrongNotes});

  final List<BattleWrongWord> words;
  final VoidCallback onBack;
  final VoidCallback onWrongNotes;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '틀린 단어', onBack: onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
        children: [
          Text('틀린 단어 ${words.length}개', style: AppText.title22),
          Text('이번 대결에서 틀린 단어예요', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          Gap.h(AppSpacing.s8),
          const Divider(),
          for (final w in words) AppResultWordRow(term: w.term, meaning: w.meaning, correct: false, example: w.example),
        ],
      ),
      bottomNavigationBar: AppBottomCta(
        children: [AppButton(label: '오답노트로 가기', expanded: true, onPressed: onWrongNotes)],
      ),
    );
  }
}
