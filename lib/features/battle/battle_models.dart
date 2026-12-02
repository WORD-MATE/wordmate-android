/// 대결 기록 요약 (`GET /battles/stats`).
class BattleStats {
  const BattleStats({required this.played, required this.winRate, required this.accuracy, required this.history});

  final int played;

  /// 퍼센트.
  final int winRate;
  final int accuracy;
  final List<BattleHistoryEntry> history;
}

/// 지난 대결 한 줄.
class BattleHistoryEntry {
  const BattleHistoryEntry({required this.id, required this.rank, required this.title, required this.subtitle, required this.score});

  final String id;

  /// null이면 중간에 나감(`이탈`).
  final int? rank;
  final String title;

  /// 예: `11.07 · 4명 중`.
  final String subtitle;
  final int score;

  String get rankLabel => rank == null ? '이탈' : '$rank위';
}

/// 대결에 쓸 단어팩 하나.
class BattlePackChoice {
  const BattlePackChoice({required this.id, required this.title, required this.subtitle, required this.official});

  final String id;
  final String title;

  /// 예: `기본 단어팩 · 24단어`.
  final String subtitle;
  final bool official;
}

/// 대결 문제 방식.
enum BattleQuestionType {
  koToEn('뜻 보고 영어 고르기'),
  enToKo('영어 보고 뜻 고르기');

  const BattleQuestionType(this.label);

  final String label;
}

/// 대결방 설정.
class BattleRoomSettings {
  const BattleRoomSettings({
    required this.packId,
    required this.questionType,
    required this.questionCount,
    required this.secondsPerQuestion,
    required this.maxPlayers,
  });

  final String packId;
  final BattleQuestionType questionType;
  final int questionCount;
  final int secondsPerQuestion;
  final int maxPlayers;
}

/// 대기실 참가자.
class BattlePlayer {
  const BattlePlayer({required this.userId, required this.name, this.subtitle, this.isMe = false, this.isHost = false});

  final String userId;
  final String name;

  /// 예: `2학년 2반 · 실버`.
  final String? subtitle;
  final bool isMe;
  final bool isHost;
}

/// 대기실.
class BattleLobby {
  const BattleLobby({
    required this.code,
    required this.packTitle,
    required this.questionTypeLabel,
    required this.questionSummary,
    required this.players,
    required this.maxPlayers,
    required this.amHost,
  });

  final String code;
  final String packTitle;

  /// 예: `영어 4지선다`.
  final String questionTypeLabel;

  /// 예: `10문항 · 문항당 10초`.
  final String questionSummary;
  final List<BattlePlayer> players;
  final int maxPlayers;
  final bool amHost;
}

/// 대결 중 한 문항.
class BattleQuestion {
  const BattleQuestion({
    required this.number,
    required this.total,
    required this.instruction,
    required this.prompt,
    required this.choices,
    required this.secondsLeft,
    required this.timeLimit,
    required this.myRank,
    required this.myScore,
  });

  final int number;
  final int total;
  final String instruction;
  final String prompt;
  final List<String> choices;
  final int secondsLeft;

  /// 문항당 제한 시간(초).
  final int timeLimit;
  final int myRank;
  final int myScore;
}

/// 대결 문항 채점 결과.
class BattleAnswerResult {
  const BattleAnswerResult({required this.correct, required this.selectedIndex, required this.correctIndex});

  final bool correct;
  final int selectedIndex;
  final int correctIndex;
}

/// 대결 결과의 한 사람.
class BattleRanking {
  const BattleRanking({
    required this.userId,
    required this.rank,
    required this.name,
    required this.correctCount,
    required this.score,
    this.isMe = false,
  });

  final String userId;
  final int rank;
  final String name;
  final int correctCount;
  final int score;
  final bool isMe;
}

/// 대결 결과.
class BattleResult {
  const BattleResult({
    required this.myRank,
    required this.myScore,
    required this.myCorrect,
    required this.total,
    required this.xpGained,
    required this.rankings,
    required this.wrongWords,
  });

  final int myRank;
  final int myScore;
  final int myCorrect;
  final int total;
  final int xpGained;
  final List<BattleRanking> rankings;
  final List<BattleWrongWord> wrongWords;
}

class BattleWrongWord {
  const BattleWrongWord({required this.term, required this.meaning, this.example});

  final String term;
  final String meaning;
  final String? example;
}
