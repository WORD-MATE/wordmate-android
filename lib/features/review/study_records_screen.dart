import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'review_models.dart';

/// Figma App-학생 `학습기록 전체`.
///
/// 학습 요약(오늘·주간·월간·전체), 이번 주 학습량 막대, 연속 학습 달력, 최근 풀이 기록.
class StudyRecordsScreen extends StatefulWidget {
  const StudyRecordsScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onPeriodChanged,
    required this.onMonthChanged,
    required this.onOpenRecord,
    this.onRetry,
  });

  final ViewState<StudyRecordsData> state;
  final VoidCallback onBack;
  final ValueChanged<RecordPeriod> onPeriodChanged;

  /// -1 이전 달, +1 다음 달.
  final ValueChanged<int> onMonthChanged;
  final ValueChanged<StudyRecordSummary> onOpenRecord;
  final VoidCallback? onRetry;

  @override
  State<StudyRecordsScreen> createState() => _StudyRecordsScreenState();
}

class _StudyRecordsScreenState extends State<StudyRecordsScreen> {
  RecordPeriod _period = RecordPeriod.week;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '학습 기록', onBack: widget.onBack),
      body: ViewStateBuilder<StudyRecordsData>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
          children: [
            AppStatisticsSummary(
              periods: [for (final p in RecordPeriod.values) p.label],
              selectedPeriod: _period.index,
              onPeriodChanged: (i) {
                setState(() => _period = RecordPeriod.values[i]);
                widget.onPeriodChanged(_period);
              },
              items: [
                AppStatItem(label: '학습한 단어', value: formatThousands(d.studiedWords), unit: '개'),
                AppStatItem(label: '푼 문제', value: formatThousands(d.solvedQuestions), unit: '문제'),
                AppStatItem(label: '정답률', value: d.accuracy.toStringAsFixed(1), unit: '%'),
              ],
            ),
            Gap.h(AppSpacing.s12),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('이번 주 학습량', style: AppText.body15.bold),
                  Text('요일별 학습한 단어 수', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                  Gap.h(AppSpacing.s16),
                  WeeklyBars(values: d.weekly),
                ],
              ),
            ),
            Gap.h(AppSpacing.s12),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: StreakCalendarView(calendar: d.streak, onMonthChanged: widget.onMonthChanged),
            ),
            if (d.recent.isNotEmpty) ...[
              Gap.h(AppSpacing.s24),
              Text('최근 풀이 기록', style: AppText.body15.bold),
              Gap.h(AppSpacing.s8),
              for (final r in d.recent) _RecordRow(record: r, onTap: () => widget.onOpenRecord(r)),
            ],
          ],
        ),
      ),
    );
  }
}

/// 월~일 막대. 가장 큰 날과 오늘(마지막 값이 있는 날)을 대표색으로.
class WeeklyBars extends StatelessWidget {
  const WeeklyBars({super.key, required this.values, this.height = 110, this.unit = '개'});

  static const days = ['월', '화', '수', '목', '금', '토', '일'];

  final List<int> values;
  final double height;

  /// 읽어 주기 단위. 예: `개`, `%`.
  final String unit;

  @override
  Widget build(BuildContext context) {
    final max = values.fold<int>(0, (a, b) => b > a ? b : a);
    final highlight = values.lastIndexWhere((v) => v > 0);
    return Semantics(
      label: [for (var i = 0; i < values.length && i < 7; i++) '${days[i]} ${values[i]}$unit'].join(', '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: AppSpacing.s8,
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.s6,
                children: [
                  Text(
                    i < values.length && values[i] > 0 ? '${values[i]}' : '',
                    style: AppText.caption11.copyWith(color: AppColors.textTertiary),
                  ),
                  Container(
                    height: max == 0 || i >= values.length ? 0 : height * values[i] / max,
                    decoration: BoxDecoration(
                      color: i == highlight ? AppColors.primary : AppColors.surfaceDisabled,
                      borderRadius: AppRadius.top(AppRadius.r4),
                    ),
                  ),
                  Text(days[i], style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// 연속 학습 달력 — 머리(불꽃 · N일 연속 · 최장 기록), 달 이동, 공부한 날 연두.
class StreakCalendarView extends StatelessWidget {
  const StreakCalendarView({super.key, required this.calendar, required this.onMonthChanged});

  final StreakCalendar calendar;
  final ValueChanged<int> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final c = calendar;
    final first = DateTime(c.year, c.month);
    final days = DateTime(c.year, c.month + 1, 0).day;
    final lead = first.weekday - 1; // 월요일 시작
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: AppSpacing.s10,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.s8),
                child: AppIcon(AppIcons.streak, size: 18, color: AppColors.error),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${c.currentStreak}일 연속 학습 중', style: AppText.body15.bold),
                  Text('최장 기록 ${c.bestStreak}일', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
          ],
        ),
        Gap.h(AppSpacing.s16),
        Row(
          children: [
            Expanded(
              child: Text(
                '${c.year}년 ${c.month}월 · ${c.studiedDays.length}일 학습',
                style: AppText.caption12.copyWith(color: AppColors.textSecondary),
              ),
            ),
            AppIconButton(icon: AppIcons.previousMonth, tooltip: '이전 달', onPressed: () => onMonthChanged(-1)),
            AppIconButton(icon: AppIcons.chevronRight, tooltip: '다음 달', onPressed: c.today != null ? null : () => onMonthChanged(1)),
          ],
        ),
        Gap.h(AppSpacing.s8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.s6,
          crossAxisSpacing: AppSpacing.s6,
          children: [
            for (final w in WeeklyBars.days)
              Center(
                child: Text(w, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              ),
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var day = 1; day <= days; day++) _DayCell(day: day, studied: c.studiedDays.contains(day), today: c.today == day),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day, required this.studied, required this.today});

  final int day;
  final bool studied;
  final bool today;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$day일${studied ? ', 학습함' : ''}${today ? ', 오늘' : ''}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(color: studied ? AppColors.primary : null, borderRadius: AppRadius.all(AppRadius.r4)),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$day',
              style: (studied ? AppText.caption12.bold : AppText.caption12).copyWith(
                color: studied ? AppColors.onPrimary : AppColors.textTertiary,
              ),
            ),
            if (today)
              Container(
                width: 3,
                height: 3,
                decoration: BoxDecoration(color: studied ? AppColors.onPrimary : AppColors.textPrimary, shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record, required this.onTap});

  final StudyRecordSummary record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s4,
          children: [
            Row(
              children: [
                AppTag(record.modeLabel),
                const Spacer(),
                Text(record.dateLabel, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              ],
            ),
            Text(record.title, style: AppText.body15.bold),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '${record.accuracy}%', style: AppText.title18.extraBold),
                  TextSpan(
                    text: '  ${record.detail}',
                    style: AppText.caption12.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
            if (record.wrongCount > 0)
              Text('틀린 단어 ${record.wrongCount}개 보기 ›', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Figma App-학생 `최근 풀이 기록` — 한 번의 학습에서 푼 단어와 다시 풀기.
class StudyRecordDetailScreen extends StatefulWidget {
  const StudyRecordDetailScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRetryWrong,
    required this.onRestart,
    this.title,
    this.onRetry,
  });

  final ViewState<StudyRecordDetail> state;
  final VoidCallback onBack;
  final VoidCallback onRetryWrong;
  final VoidCallback onRestart;
  final String? title;
  final VoidCallback? onRetry;

  @override
  State<StudyRecordDetailScreen> createState() => _StudyRecordDetailScreenState();
}

class _StudyRecordDetailScreenState extends State<StudyRecordDetailScreen> {
  bool _wrongOnly = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.state.dataOrNull;
    return Scaffold(
      appBar: AppTopBar.back(title: d?.title ?? widget.title ?? '', onBack: widget.onBack),
      body: ViewStateBuilder<StudyRecordDetail>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, d) {
          final words = _wrongOnly ? d.words.where((w) => !w.correct).toList() : d.words;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              Text(d.subtitle, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
              Gap.h(AppSpacing.s12),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('푼 단어 ${d.words.length}', style: AppText.body14.bold)),
                        Text('틀린 단어만', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                        Gap.w(AppSpacing.s8),
                        AppSwitch(value: _wrongOnly, semanticLabel: '틀린 단어만', onChanged: (v) => setState(() => _wrongOnly = v)),
                      ],
                    ),
                    for (final w in words) AppResultWordRow(term: w.term, meaning: w.meaning, correct: w.correct),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: d == null
          ? null
          : AppBottomCta(
              children: [
                if (d.wrongCount > 0) AppButton(label: '틀린 ${d.wrongCount}개 다시 풀기', expanded: true, onPressed: widget.onRetryWrong),
                AppButton(label: '같은 설정으로 다시 풀기', variant: AppButtonVariant.secondary, expanded: true, onPressed: widget.onRestart),
              ],
            ),
    );
  }
}
