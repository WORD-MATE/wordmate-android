import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/screen_section.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import '../../common/widgets/highlight_text.dart';
import 'review_models.dart';

/// 오늘의 문장 동작들.
class MorningActions {
  const MorningActions({
    required this.onBack,
    required this.onListen,
    required this.onSpeakKeyword,
    required this.onToggleStar,
    required this.onStartQuiz,
    required this.onSaveKeywords,
    required this.onOpenPast,
  });

  final VoidCallback onBack;
  final VoidCallback onListen;
  final ValueChanged<MorningKeyword> onSpeakKeyword;
  final ValueChanged<MorningKeyword> onToggleStar;
  final VoidCallback onStartQuiz;
  final VoidCallback onSaveKeywords;
  final ValueChanged<PastSentence> onOpenPast;
}

/// Figma App-학생 `모니스페셜` · `핵심어휘 퀴즈풀기`.
///
/// 날짜·연속 꼬리표 · 문장(핵심어 강조) · 해석 · `문장 듣기`, 핵심 어휘 카드(이전/다음),
/// 오늘의 퀴즈 카드, 지난 문장.
class MorningScreen extends StatefulWidget {
  const MorningScreen({super.key, required this.state, required this.actions, this.onRetry});

  final ViewState<MorningData> state;
  final MorningActions actions;
  final VoidCallback? onRetry;

  @override
  State<MorningScreen> createState() => _MorningScreenState();
}

class _MorningScreenState extends State<MorningScreen> {
  int _keyword = 0;

  @override
  Widget build(BuildContext context) {
    final a = widget.actions;
    return Scaffold(
      appBar: AppTopBar.back(title: '오늘의 문장', onBack: a.onBack),
      body: ViewStateBuilder<MorningData>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, d) {
          final last = d.keywords.length - 1;
          final k = d.keywords.isEmpty ? null : d.keywords[_keyword.clamp(0, last)];
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s12,
                  children: [
                    Row(
                      spacing: AppSpacing.s6,
                      children: [
                        Text(d.dateLabel, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                        if (d.streakDays != null)
                          AppTag('${d.streakDays}일 연속', background: AppColors.primary, foreground: AppColors.onPrimary),
                      ],
                    ),
                    Text.rich(
                      TextSpan(
                        style: AppText.title22.copyWith(height: 1.35),
                        children: underlineKeywords(d.sentence, [for (final k in d.keywords) k.term]),
                      ),
                    ),
                    Text(d.translation, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
                    AppChipButton(label: '문장 듣기', icon: AppIcons.volume, size: AppChipButtonSize.medium, onPressed: a.onListen),
                  ],
                ),
              ),
              if (k != null)
                ScreenSection(
                  title: '핵심 어휘',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s12,
                    children: [
                      Text('${_keyword + 1} / ${d.keywords.length}', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                      _KeywordCard(
                        index: _keyword + 1,
                        keyword: k,
                        onSpeak: () => a.onSpeakKeyword(k),
                        onToggleStar: () => a.onToggleStar(k),
                      ),
                      Row(
                        children: [
                          AppChipButton(
                            label: '이전',
                            icon: AppIcons.arrowLeft,
                            size: AppChipButtonSize.medium,
                            onPressed: _keyword == 0 ? null : () => setState(() => _keyword--),
                          ),
                          Expanded(
                            child: _Dots(count: d.keywords.length, current: _keyword),
                          ),
                          if (_keyword < last)
                            AppChipButton(
                              label: '다음',
                              icon: AppIcons.chevronRight,
                              size: AppChipButtonSize.medium,
                              onPressed: () => setState(() => _keyword++),
                            )
                          else
                            AppChipButton(
                              label: '퀴즈 풀기',
                              icon: AppIcons.chevronRight,
                              variant: AppChipButtonVariant.primary,
                              size: AppChipButtonSize.medium,
                              onPressed: a.onStartQuiz,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              Gap.h(AppSpacing.s20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s4,
                  children: [
                    Text('오늘의 퀴즈', style: AppText.body15.bold),
                    Text(d.quizSummary, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                    Gap.h(AppSpacing.s8),
                    AppButton(label: d.completed ? '퀴즈 다시 풀기' : '퀴즈 풀고 XP 받기', expanded: true, onPressed: a.onStartQuiz),
                    Center(
                      child: AppChipButton(
                        label: '핵심 어휘 내 단어팩에 저장',
                        icon: AppIcons.plus,
                        variant: AppChipButtonVariant.plain,
                        onPressed: a.onSaveKeywords,
                      ),
                    ),
                  ],
                ),
              ),
              if (d.pastSentences.isNotEmpty)
                ScreenSection(
                  title: '지난 문장',
                  child: Column(
                    children: [
                      for (final p in d.pastSentences)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          onTap: () => a.onOpenPast(p),
                          title: Text(p.sentence, style: AppText.body14.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(p.dateLabel, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                          trailing: p.completed ? const AppIcon(AppIcons.completed, size: 18, color: AppColors.primary) : null,
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _KeywordCard extends StatelessWidget {
  const _KeywordCard({required this.index, required this.keyword, required this.onSpeak, required this.onToggleStar});

  final int index;
  final MorningKeyword keyword;
  final VoidCallback onSpeak;
  final VoidCallback onToggleStar;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Row(
            children: [
              Text(index.toString().padLeft(2, '0'), style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              const Spacer(),
              AppIconButton(icon: AppIcons.volume, tooltip: '${keyword.term} 발음 듣기', onPressed: onSpeak),
              AppIconButton(
                icon: keyword.starred ? AppIcons.starFilled : AppIcons.starOutline,
                tooltip: keyword.starred ? '즐겨찾기 해제' : '즐겨찾기',
                color: keyword.starred ? AppColors.favorite : AppColors.textTertiary,
                onPressed: onToggleStar,
              ),
            ],
          ),
          Text(keyword.term, style: AppText.heading28),
          Text(keyword.meaning, style: AppText.body15.copyWith(color: AppColors.textSecondary)),
          if (keyword.example != null) ...[
            Gap.h(AppSpacing.s12),
            Text(keyword.example!, style: AppText.body13.copyWith(color: AppColors.textTertiary)),
          ],
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.s4,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: i == current ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == current ? AppColors.primary : AppColors.border,
                borderRadius: AppRadius.all(AppRadius.r4),
              ),
            ),
        ],
      ),
    );
  }
}

/// Figma App-학생 `문제` · `틀림` — 오늘의 문장 퀴즈.
class MorningQuizScreen extends StatelessWidget {
  const MorningQuizScreen({
    super.key,
    required this.question,
    required this.onClose,
    required this.onAnswer,
    required this.onNext,
    this.feedback,
    this.onRetry,
  });

  final ViewState<MorningQuestion> question;
  final MorningFeedback? feedback;
  final VoidCallback onClose;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final q = question.dataOrNull;
    final fb = feedback;
    return Scaffold(
      appBar: AppStudyProgressBar(current: q?.number ?? 0, total: q?.total ?? 0, onClose: onClose),
      body: ViewStateBuilder<MorningQuestion>(
        state: question,
        onRetry: onRetry,
        builder: (context, q) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppTag(q.typeLabel, background: AppColors.primary, foreground: AppColors.onPrimary),
            ),
            Gap.h(AppSpacing.s8),
            Text(q.question, style: AppText.title18),
            Gap.h(AppSpacing.s16),
            for (var i = 0; i < q.choices.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: AppAnswerOption(
                  index: i + 1,
                  label: q.choices[i],
                  state: fb == null
                      ? AppAnswerState.idle
                      : i == fb.correctIndex
                      ? AppAnswerState.correct
                      : i == fb.selectedIndex
                      ? AppAnswerState.incorrect
                      : AppAnswerState.dimmed,
                  onTap: fb == null ? () => onAnswer(i) : null,
                ),
              ),
            if (fb != null) ...[
              Gap.h(AppSpacing.s8),
              AppExplanation(title: fb.correct ? '정답이에요' : '오답이에요', body: fb.explanation, correct: fb.correct),
            ],
          ],
        ),
      ),
      bottomNavigationBar: fb == null || q == null
          ? null
          : AppBottomCta(
              children: [AppButton(label: q.number >= q.total ? '결과 보기' : '다음', expanded: true, onPressed: onNext)],
            ),
    );
  }
}

/// Figma App-학생 `끝` — 오늘의 문장 완료.
class MorningDoneScreen extends StatelessWidget {
  const MorningDoneScreen({super.key, required this.result, required this.onClose, required this.onHome, required this.onReview});

  final MorningDone result;
  final VoidCallback onClose;
  final VoidCallback onHome;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.close(onClose: onClose),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r8)),
                  child: const Padding(
                    padding: EdgeInsets.all(AppSpacing.s12),
                    child: AppIcon(AppIcons.sentence, size: 28, color: AppColors.learning),
                  ),
                ),
              ),
              Gap.h(AppSpacing.s8),
              Text('오늘의 문장 완료!', textAlign: TextAlign.center, style: AppText.title22),
              Text(
                '${result.total}문제 중 ${result.correct}문제 맞혔어요',
                textAlign: TextAlign.center,
                style: AppText.body13.copyWith(color: AppColors.textSecondary),
              ),
              Gap.h(AppSpacing.s4),
              Center(
                child: DecoratedBox(
                  decoration: const BoxDecoration(gradient: AppGradients.limeBand),
                  child: Text('+${result.xp} XP', style: AppText.title22.extraBold),
                ),
              ),
              if (result.streakDays != null)
                Text(
                  '${result.streakDays}일 연속 참여 중이에요',
                  textAlign: TextAlign.center,
                  style: AppText.caption12.copyWith(color: AppColors.textTertiary),
                ),
              Gap.h(AppSpacing.s16),
              AppButton(label: '홈으로', expanded: true, onPressed: onHome),
              AppButton(label: '문장 다시 보기', variant: AppButtonVariant.secondary, expanded: true, onPressed: onReview),
            ],
          ),
        ),
      ),
    );
  }
}
