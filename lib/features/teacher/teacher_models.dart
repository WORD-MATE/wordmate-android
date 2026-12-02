/// 학교의 반 하나.
class SchoolClass {
  const SchoolClass({required this.id, required this.label});

  final String id;

  /// 예: `1학년 3반`.
  final String label;
}

/// 반 선택 화면 데이터 (`GET /teachers/me/classes`).
class ClassSelectData {
  const ClassSelectData({required this.teacherName, required this.classes, this.selectedIds = const {}});

  final String teacherName;
  final List<SchoolClass> classes;

  /// 이미 담당으로 고른 반.
  final Set<String> selectedIds;
}

/// 많이 틀린 단어.
class WrongWordStat {
  const WrongWordStat({required this.word, required this.meaning, required this.wrongRate});

  final String word;
  final String meaning;

  /// 0–100.
  final int wrongRate;
}

/// 교사 홈의 담당 반 요약.
class ClassSummary {
  const ClassSummary({
    required this.classId,
    required this.label,
    required this.studentCount,
    required this.todayStudied,
    required this.participation,
    required this.accuracy,
    required this.wordsPerStudent,
  });

  final String classId;
  final String label;
  final int studentCount;
  final int todayStudied;
  final int participation;
  final int accuracy;
  final int wordsPerStudent;
}

/// 교사 홈 (`GET /teachers/me/home`).
class TeacherHomeData {
  const TeacherHomeData({
    required this.teacherName,
    required this.dateLabel,
    required this.totalStudents,
    required this.todayStudied,
    required this.weekLabel,
    required this.classes,
    required this.wrongWords,
    this.morningSentence,
  });

  final String teacherName;

  /// 예: `11월 8일 토요일`.
  final String dateLabel;
  final int totalStudents;
  final int todayStudied;

  /// 예: `이번 주 · 11월 2일 ~ 8일`.
  final String weekLabel;
  final List<ClassSummary> classes;
  final List<WrongWordStat> wrongWords;
  final String? morningSentence;
}

/// 학급 대시보드 기간.
enum DashboardPeriod {
  weekly('주간'),
  monthly('월간');

  const DashboardPeriod(this.label);

  final String label;
}

/// 학급 학생 한 명.
class StudentStat {
  const StudentStat({
    required this.userId,
    required this.name,
    required this.studentNo,
    required this.participated,
    this.accuracy,
    this.lastStudied,
  });

  final String userId;
  final String name;

  /// 예: `1301`.
  final String studentNo;
  final bool participated;
  final int? accuracy;

  /// 예: `어제`, `10일 전`.
  final String? lastStudied;
}

/// 학급 대시보드 (`GET /classes/{classId}/dashboard`).
class ClassDashboardData {
  const ClassDashboardData({
    required this.participation,
    required this.participatedCount,
    required this.studentCount,
    required this.accuracy,
    required this.accuracyDelta,
    required this.wordsPerStudent,
    required this.todayStudied,
    required this.students,
    required this.dailyParticipation,
    required this.wrongWords,
  });

  final int participation;
  final int participatedCount;
  final int studentCount;
  final int accuracy;

  /// 지난 기간 대비 %p.
  final int accuracyDelta;
  final int wordsPerStudent;
  final int todayStudied;
  final List<StudentStat> students;

  /// 월–일 참여율(0–100).
  final List<int> dailyParticipation;
  final List<WrongWordStat> wrongWords;

  int get inactiveCount => students.where((s) => !s.participated).length;
}

/// 학생 자세히 (`GET /classes/{classId}/students/{userId}`).
class StudentDetail {
  const StudentDetail({
    required this.name,
    required this.subtitle,
    required this.hasRecord,
    this.wordsStudied = 0,
    this.accuracy = 0,
    this.streakDays = 0,
    this.battles = 0,
    this.wrongWords = const [],
  });

  final String name;

  /// 예: `1학년 3반 · 1301 · 최근 학습 어제`.
  final String subtitle;
  final bool hasRecord;
  final int wordsStudied;
  final int accuracy;
  final int streakDays;
  final int battles;
  final List<String> wrongWords;
}
