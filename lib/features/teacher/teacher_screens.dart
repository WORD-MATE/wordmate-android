import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import '../review/study_records_screen.dart' show WeeklyBars;
import 'teacher_models.dart';

/// 교사 홈 동작들.
class TeacherHomeActions {
  const TeacherHomeActions({
    required this.onNotifications,
    required this.onCreateBattle,
    required this.onChangeClasses,
    required this.onOpenClass,
    required this.onMorning,
  });

  final VoidCallback onNotifications;
  final VoidCallback onCreateBattle;
  final VoidCallback onChangeClasses;
  final ValueChanged<ClassSummary> onOpenClass;
  final VoidCallback onMorning;
}

/// Figma App-교사 `교사 메인` — 인사, 교사용 대결방, 담당 반 요약, 많이 틀린 단어, 오늘의 문장.
class TeacherHomeScreen extends StatelessWidget {
  const TeacherHomeScreen({
    super.key,
    required this.state,
    required this.actions,
    this.hasUnreadNotifications = false,
    this.onRetry,
  });

  final ViewState<TeacherHomeData> state;
  final TeacherHomeActions actions;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final a = actions;
    return Scaffold(
      appBar: AppTopBar.home(actions: [
        AppIconButton(icon: AppIcons.notification, tooltip: '알림', showDot: hasUnreadNotifications, onPressed: a.onNotifications),
      ]),
      body: ViewStateBuilder<TeacherHomeData>(
        state: state,
        onRetry: onRetry,
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s4, AppSpacing.s20, AppSpacing.s32),
          children: [
            Text(d.dateLabel, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
            Gap.h(AppSpacing.s4),
            Text('${d.teacherName} 선생님, 안녕하세요', style: AppText.title20),
            Gap.h(AppSpacing.s4),
            Text.rich(
              TextSpan(
                style: AppText.caption12.copyWith(color: AppColors.textSecondary),
                children: [
                  TextSpan(text: '오늘 담당 반 학생 ${d.totalStudents}명 중 '),
                  TextSpan(text: '${d.todayStudied}명', style: AppText.caption12.bold.copyWith(color: AppColors.textPrimary)),
                  const TextSpan(text: '이 학습했어요'),
                ],
              ),
            ),
            Gap.h(AppSpacing.s14),
            AppButton(label: '교사용 대결방 만들기', leadingIcon: AppIcons.quickBattle, expanded: true, onPressed: a.onCreateBattle),
            Gap.h(AppSpacing.s24),
            AppSectionHeader(title: '담당 반', actionLabel: '반 바꾸기', onAction: a.onChangeClasses),
            Text(d.weekLabel, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            Gap.h(AppSpacing.s8),
            if (d.classes.isEmpty)
              AppEmptyView(
                title: '담당 반이 없어요',
                action: AppChipButton(label: '반 고르기', onPressed: a.onChangeClasses),
              ),
            for (final c in d.classes) ...[
              _ClassCard(summary: c, onTap: () => a.onOpenClass(c)),
              Gap.h(AppSpacing.s8),
            ],
            Gap.h(AppSpacing.s16),
            Text('많이 틀린 단어', style: AppText.title17),
            Text('이번 주 담당 반 전체', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            Gap.h(AppSpacing.s8),
            WrongWordList(words: d.wrongWords),
            if (d.morningSentence != null) ...[
              Gap.h(AppSpacing.s16),
              AppCard(
                onTap: a.onMorning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s6,
                  children: [
                    Text('오늘의 문장', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                    Text(d.morningSentence!, style: AppText.body14.bold),
                    Text('문장 보기 ›', style: AppText.caption11.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.summary, required this.onTap});

  final ClassSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = summary;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(c.label, style: AppText.title17)),
              const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
            ],
          ),
          Text('${c.studentCount}명 · 오늘 ${c.todayStudied}명 학습', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
          Gap.h(AppSpacing.s16),
          Row(
            children: [
              Expanded(child: AppStatItem(label: '참여율', value: '${c.participation}', unit: '%')),
              Expanded(child: AppStatItem(label: '평균 정답률', value: '${c.accuracy}', unit: '%')),
              Expanded(child: AppStatItem(label: '1인당 단어', value: formatThousands(c.wordsPerStudent), unit: '개')),
            ],
          ),
        ],
      ),
    );
  }
}

/// 많이 틀린 단어 목록 — 순위 · 단어 · 뜻 · 오답률.
class WrongWordList extends StatelessWidget {
  const WrongWordList({super.key, required this.words});

  final List<WrongWordStat> words;

  @override
  Widget build(BuildContext context) {
    if (words.isEmpty) {
      return AppCard(
        child: Text('아직 틀린 단어 기록이 없어요.', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s4),
      child: Column(
        children: [
          for (var i = 0; i < words.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  SizedBox(
                    width: 14,
                    child: Text('${i + 1}', style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(words[i].word, style: AppText.body14.bold),
                        Text(words[i].meaning, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                      ],
                    ),
                  ),
                  Text('${words[i].wrongRate}% 오답', style: AppText.caption12.bold.copyWith(color: AppColors.error)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 학생 목록 거르기.
enum StudentFilter { all, inactive, lowAccuracy }

/// 학급 대시보드 동작들.
class ClassDashboardActions {
  const ClassDashboardActions({
    required this.onClassChanged,
    required this.onPeriodChanged,
    required this.onCreateBattle,
    required this.onOpenStudent,
    required this.onSettings,
    required this.onNotifications,
  });

  final ValueChanged<SchoolClass> onClassChanged;
  final ValueChanged<DashboardPeriod> onPeriodChanged;
  final VoidCallback onCreateBattle;
  final ValueChanged<StudentStat> onOpenStudent;
  final VoidCallback onSettings;
  final VoidCallback onNotifications;
}

/// Figma App-교사 `학급 대시보드` — 반 · 기간, 참여율 · 정답률 · 1인당 단어 · 미참여, 학생 목록, 요일별 참여율, 자주 틀린 단어.
class ClassDashboardScreen extends StatefulWidget {
  const ClassDashboardScreen({
    super.key,
    required this.classes,
    required this.selectedClassId,
    required this.period,
    required this.state,
    required this.actions,
    this.hasUnreadNotifications = false,
    this.onRetry,
  });

  /// 담당 반. 비어 있으면 반 고르기 안내.
  final ViewState<List<SchoolClass>> classes;
  final String? selectedClassId;
  final DashboardPeriod period;
  final ViewState<ClassDashboardData> state;
  final ClassDashboardActions actions;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;

  /// `정답률 70% 이하` 기준.
  static const lowAccuracy = 70;

  @override
  State<ClassDashboardScreen> createState() => _ClassDashboardScreenState();
}

class _ClassDashboardScreenState extends State<ClassDashboardScreen> {
  StudentFilter _filter = StudentFilter.all;
  String _query = '';

  List<StudentStat> _students(ClassDashboardData d) {
    final q = _query.trim();
    return [
      for (final s in d.students)
        if (switch (_filter) {
              StudentFilter.all => true,
              StudentFilter.inactive => !s.participated,
              StudentFilter.lowAccuracy => s.accuracy != null && s.accuracy! <= ClassDashboardScreen.lowAccuracy,
            } &&
            (q.isEmpty || s.name.contains(q) || s.studentNo.contains(q)))
          s,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.actions;
    final classes = widget.classes.dataOrNull ?? const <SchoolClass>[];
    return Scaffold(
      appBar: AppTopBar.title(title: '학급', actions: [
        AppIconButton(icon: AppIcons.appearance, tooltip: '설정', onPressed: a.onSettings),
        AppIconButton(icon: AppIcons.notification, tooltip: '알림', showDot: widget.hasUnreadNotifications, onPressed: a.onNotifications),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
        children: [
          AppFilterChipBar(children: [
            for (final c in classes)
              AppFilterChip(label: c.label, selected: c.id == widget.selectedClassId, onTap: () => a.onClassChanged(c)),
          ]),
          Gap.h(AppSpacing.s10),
          Row(
            spacing: AppSpacing.s8,
            children: [
              SizedBox(
                width: 110,
                child: AppSegmentedTab(
                  labels: [for (final p in DashboardPeriod.values) p.label],
                  selectedIndex: widget.period.index,
                  onChanged: (i) => a.onPeriodChanged(DashboardPeriod.values[i]),
                ),
              ),
              AppChipButton(
                label: '대결방 만들기',
                icon: AppIcons.quickBattle,
                variant: AppChipButtonVariant.primary,
                size: AppChipButtonSize.medium,
                onPressed: a.onCreateBattle,
              ),
            ],
          ),
          Gap.h(AppSpacing.s16),
          ViewStateBuilder<ClassDashboardData>(
            state: widget.state,
            onRetry: widget.onRetry,
            builder: (context, d) => _body(d),
          ),
        ],
      ),
    );
  }

  Widget _body(ClassDashboardData d) {
    final a = widget.actions;
    final students = _students(d);
    final periodWord = widget.period == DashboardPeriod.weekly ? '주' : '달';
    final low = d.students.where((s) => s.accuracy != null && s.accuracy! <= ClassDashboardScreen.lowAccuracy).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: _Tile(
                label: '이번 $periodWord 참여율',
                value: '${d.participation}',
                unit: '%',
                note: '${d.participatedCount}/${d.studentCount}명 학습',
              ),
            ),
            Expanded(
              child: _Tile(
                label: '평균 정답률',
                value: '${d.accuracy}',
                unit: '%',
                note: '${d.accuracyDelta >= 0 ? '▲' : '▼'} ${d.accuracyDelta.abs()}%p 지난$periodWord 대비',
                noteColor: d.accuracyDelta >= 0 ? AppColors.info : AppColors.error,
              ),
            ),
          ],
        ),
        Gap.h(AppSpacing.s8),
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: _Tile(
                label: '1인당 학습 단어',
                value: formatThousands(d.wordsPerStudent),
                unit: '개',
                note: '오늘 ${d.todayStudied}명 학습',
              ),
            ),
            Expanded(
              child: _Tile(
                label: '미참여',
                value: '${d.inactiveCount}',
                unit: '명',
                valueColor: d.inactiveCount > 0 ? AppColors.error : null,
                note: '학생 보기',
                onTap: () => setState(() => _filter = StudentFilter.inactive),
              ),
            ),
          ],
        ),
        Gap.h(AppSpacing.s20),
        AppFilterChipBar(children: [
          AppFilterChip(label: '전체', count: d.students.length, selected: _filter == StudentFilter.all, onTap: () => setState(() => _filter = StudentFilter.all)),
          AppFilterChip(label: '미참여', count: d.inactiveCount, selected: _filter == StudentFilter.inactive, onTap: () => setState(() => _filter = StudentFilter.inactive)),
          AppFilterChip(
            label: '정답률 ${ClassDashboardScreen.lowAccuracy}% 이하',
            count: low,
            selected: _filter == StudentFilter.lowAccuracy,
            onTap: () => setState(() => _filter = StudentFilter.lowAccuracy),
          ),
        ]),
        Gap.h(AppSpacing.s8),
        AppSearchInput(hintText: '이름·학번 검색', onChanged: (q) => setState(() => _query = q)),
        Gap.h(AppSpacing.s8),
        if (students.isEmpty)
          const AppEmptyView(title: '해당하는 학생이 없어요')
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s4),
            child: Column(
              children: [
                for (var i = 0; i < students.length; i++) ...[
                  if (i > 0) const Divider(),
                  _StudentRow(index: i + 1, student: students[i], onTap: () => a.onOpenStudent(students[i])),
                ],
              ],
            ),
          ),
        Gap.h(AppSpacing.s6),
        Text('학생을 누르면 자세히 볼 수 있어요.',
            textAlign: TextAlign.end, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
        Gap.h(AppSpacing.s20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('요일별 참여율', style: AppText.body14.bold),
              Text('이번 $periodWord · 반 학생 중 학습한 비율', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              Gap.h(AppSpacing.s16),
              WeeklyBars(values: d.dailyParticipation, unit: '%'),
            ],
          ),
        ),
        Gap.h(AppSpacing.s20),
        Text('자주 틀린 단어', style: AppText.title17),
        Gap.h(AppSpacing.s8),
        WrongWordList(words: d.wrongWords),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.unit,
    required this.note,
    this.noteColor,
    this.valueColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String unit;
  final String note;
  final Color? noteColor;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Text(label, style: AppText.caption11.copyWith(color: AppColors.textSecondary)),
          Text.rich(TextSpan(children: [
            TextSpan(text: value, style: AppText.title20.copyWith(color: valueColor)),
            TextSpan(text: ' $unit', style: AppText.caption12.copyWith(color: valueColor ?? AppColors.textSecondary)),
          ])),
          Text(note, style: AppText.caption11.copyWith(color: noteColor ?? AppColors.textTertiary)),
        ],
      ),
    );
  }
}

class _StudentRow extends StatelessWidget {
  const _StudentRow({required this.index, required this.student, required this.onTap});

  final int index;
  final StudentStat student;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = student;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
        child: Row(
          spacing: AppSpacing.s10,
          children: [
            SizedBox(width: 16, child: Text('$index', style: AppText.caption12.copyWith(color: AppColors.textTertiary))),
            const AppAvatar(size: 32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.name, style: AppText.body14.bold),
                  Text(s.studentNo, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: AppSpacing.s2,
              children: [
                if (s.participated)
                  Text('${s.accuracy ?? 0}%', style: AppText.body13.bold)
                else
                  const AppTag('미참여', background: AppColors.error, foreground: Palette.gray01),
                if (s.lastStudied != null)
                  Text(s.lastStudied!, style: AppText.caption11.copyWith(color: s.participated ? AppColors.textTertiary : AppColors.error)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Figma App-교사 `열심히 하는 사람` · `안하는 사람` — 학생 자세히 시트.
Future<void> showStudentSheet(BuildContext context, {required StudentDetail student}) => showAppSheet<void>(
      context,
      builder: (context) => StudentDetailSheet(student: student, onClose: () => Navigator.of(context).pop()),
    );

class StudentDetailSheet extends StatelessWidget {
  const StudentDetailSheet({super.key, required this.student, required this.onClose});

  final StudentDetail student;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final s = student;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(s.name, style: AppText.title17),
          Text(s.subtitle, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
          Gap.h(AppSpacing.s16),
          if (!s.hasRecord)
            Container(
              padding: const EdgeInsets.all(AppSpacing.s12),
              decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
              child: Text('이번 주 학습 기록이 없어요.', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
            )
          else ...[
            Row(
              children: [
                Expanded(child: AppStatItem(label: '학습 단어', value: formatThousands(s.wordsStudied), unit: '개')),
                Expanded(child: AppStatItem(label: '정답률', value: '${s.accuracy}', unit: '%')),
              ],
            ),
            Gap.h(AppSpacing.s12),
            Row(
              children: [
                Expanded(child: AppStatItem(label: '연속 학습', value: '${s.streakDays}', unit: '일')),
                Expanded(child: AppStatItem(label: '대결 참여', value: '${s.battles}', unit: '회')),
              ],
            ),
            if (s.wrongWords.isNotEmpty) ...[
              Gap.h(AppSpacing.s16),
              Text('자주 틀린 단어', style: AppText.caption11.copyWith(color: AppColors.textSecondary)),
              Gap.h(AppSpacing.s6),
              Wrap(spacing: AppSpacing.s6, runSpacing: AppSpacing.s6, children: [for (final w in s.wrongWords) AppTag(w)]),
            ],
          ],
          Gap.h(AppSpacing.s20),
          AppButton(label: '닫기', variant: AppButtonVariant.secondary, expanded: true, onPressed: onClose),
        ],
      ),
    );
  }
}
