/// 오답노트 한 장.
class WrongNote {
  const WrongNote({
    required this.id,
    required this.quizTypeLabel,
    required this.term,
    required this.meaning,
    required this.wrongCount,
    required this.footnote,
  });

  final String id;

  /// 예: `영어 4지선다`, `한→영 직접 입력`.
  final String quizTypeLabel;
  final String term;
  final String meaning;
  final int wrongCount;

  /// 예: `학습 · 11.08`, `11.06 졸업`.
  final String footnote;
}

/// 오답노트 거르기 칩 (문제 방식별 개수).
class WrongNoteFilter {
  const WrongNoteFilter({required this.id, required this.label, required this.count});

  /// 서버 값 (`QUESTION_TYPE`). null이면 전체.
  final String? id;
  final String label;
  final int count;
}

/// 오답노트 화면 데이터.
class WrongNotesData {
  const WrongNotesData({required this.activeCount, required this.graduatedCount, required this.filters, required this.notes});

  final int activeCount;
  final int graduatedCount;

  /// 오답 탭의 문제 방식 칩. 맨 앞이 `전체`.
  final List<WrongNoteFilter> filters;

  /// 지금 탭의 카드들.
  final List<WrongNote> notes;
}

/// 오답노트 위 드롭다운 세 개에 지금 고른 값.
class WrongNoteScope {
  const WrongNoteScope({this.packLabel = '모든 단어팩', this.periodLabel = '전체 기간', this.sourceLabel = '모든 출처'});

  final String packLabel;
  final String periodLabel;
  final String sourceLabel;
}

/// 오늘의 문장 핵심 어휘.
class MorningKeyword {
  const MorningKeyword({required this.term, required this.meaning, this.example, this.starred = false});

  final String term;
  final String meaning;
  final String? example;
  final bool starred;
}

/// 지난 문장 한 줄.
class PastSentence {
  const PastSentence({required this.date, required this.dateLabel, required this.sentence, required this.completed});

  /// `YYYY-MM-DD`.
  final String date;
  final String dateLabel;
  final String sentence;
  final bool completed;
}

/// Figma `모니스페셜` — 오늘의 문장.
class MorningData {
  const MorningData({
    required this.dateLabel,
    required this.sentence,
    required this.translation,
    required this.keywords,
    required this.quizSummary,
    required this.completed,
    this.streakDays,
    this.pastSentences = const [],
  });

  /// 예: `11월 8일 토요일`.
  final String dateLabel;
  final int? streakDays;
  final String sentence;
  final String translation;
  final List<MorningKeyword> keywords;

  /// 예: `빈칸 채우기 · 뜻 맞추기 · 질문형 3문제 · +10 XP`.
  final String quizSummary;
  final bool completed;
  final List<PastSentence> pastSentences;
}

/// 오늘의 문장 퀴즈 한 문제.
class MorningQuestion {
  const MorningQuestion({
    required this.number,
    required this.total,
    required this.typeLabel,
    required this.question,
    required this.choices,
  });

  final int number;
  final int total;

  /// 예: `뜻 맞추기`.
  final String typeLabel;

  /// 예: `문장에서 "shape"의 뜻으로 알맞은 것은?`.
  final String question;
  final List<String> choices;
}

/// 오늘의 문장 퀴즈 채점 결과.
class MorningFeedback {
  const MorningFeedback({required this.correct, required this.selectedIndex, required this.correctIndex, required this.explanation});

  final bool correct;
  final int selectedIndex;
  final int correctIndex;
  final String explanation;
}

/// 오늘의 문장 완료.
class MorningDone {
  const MorningDone({required this.total, required this.correct, required this.xp, this.streakDays});

  final int total;
  final int correct;
  final int xp;
  final int? streakDays;
}

/// 학습 기록 요약 기간.
enum RecordPeriod {
  today('오늘'),
  week('주간'),
  month('월간'),
  all('전체');

  const RecordPeriod(this.label);

  final String label;
}

/// 학습 기록 화면 데이터.
class StudyRecordsData {
  const StudyRecordsData({
    required this.studiedWords,
    required this.solvedQuestions,
    required this.accuracy,
    required this.weekly,
    required this.streak,
    required this.recent,
  });

  final int studiedWords;
  final int solvedQuestions;

  /// 퍼센트. 예: 82.1.
  final double accuracy;

  /// 월~일 학습한 단어 수 (7개).
  final List<int> weekly;
  final StreakCalendar streak;
  final List<StudyRecordSummary> recent;
}

/// 연속 학습 달력.
class StreakCalendar {
  const StreakCalendar({
    required this.currentStreak,
    required this.bestStreak,
    required this.year,
    required this.month,
    required this.studiedDays,
    required this.today,
  });

  final int currentStreak;
  final int bestStreak;
  final int year;
  final int month;

  /// 공부한 날짜(일).
  final Set<int> studiedDays;

  /// 이번 달이면 오늘 날짜, 아니면 null.
  final int? today;
}

/// 최근 풀이 기록 한 줄.
class StudyRecordSummary {
  const StudyRecordSummary({
    required this.id,
    required this.modeLabel,
    required this.dateLabel,
    required this.title,
    required this.accuracy,
    required this.detail,
    required this.wrongCount,
  });

  final String id;

  /// 예: `4지선다`.
  final String modeLabel;

  /// 예: `11월 8일`.
  final String dateLabel;
  final String title;
  final int accuracy;

  /// 예: `20문제 · 영→한`.
  final String detail;
  final int wrongCount;
}

/// 최근 풀이 기록 상세.
class StudyRecordDetail {
  const StudyRecordDetail({required this.title, required this.subtitle, required this.words});

  final String title;

  /// 예: `4지선다 · 영→한 · 11월 8일 16:40`.
  final String subtitle;
  final List<({String term, String meaning, bool correct})> words;

  int get wrongCount => words.where((w) => !w.correct).length;
}
