/// 홈 화면 데이터 (`GET /home`, `GET /users/me`, `GET /xp/today` 등을 합친 것).
///
/// null인 항목은 그 구획을 숨긴다. 예: 교사는 [missions]와 [ranking]이 null.
class HomeData {
  const HomeData({
    required this.userName,
    required this.todayXp,
    required this.dailyXpGoal,
    this.streakDays,
    this.tierName,
    this.level,
    this.levelProgress,
    this.reviewDueCount,
    this.wrongNoteCount,
    this.continueStudy,
    this.morning,
    this.missions,
    this.ranking,
  });

  /// 인사말 이름. 예: `한국`.
  final String userName;

  final int? streakDays;

  /// 예: `실버`.
  final String? tierName;
  final int? level;

  /// 다음 레벨까지 0~1.
  final double? levelProgress;

  final int todayXp;
  final int dailyXpGoal;

  /// 오늘 복습할 단어 수.
  final int? reviewDueCount;

  /// 오답노트 단어 수.
  final int? wrongNoteCount;

  final ContinueStudy? continueStudy;
  final MorningSentence? morning;
  final List<DailyMission>? missions;
  final HomeRanking? ranking;
}

/// `이어서 학습` 카드.
class ContinueStudy {
  const ContinueStudy({required this.sessionId, required this.title, required this.description, required this.answered, required this.total});

  final String sessionId;

  /// 예: `수능 필수 영단어 Day 12`.
  final String title;

  /// 예: `기본 단어팩 · 4지선다 · 영→한 · 12번부터`.
  final String description;

  final int answered;
  final int total;
}

/// `오늘의 문장` 카드.
class MorningSentence {
  const MorningSentence({required this.dateLabel, required this.sentence, required this.keywords, required this.completed});

  /// 예: `11월 8일`.
  final String dateLabel;

  final String sentence;

  /// 밑줄을 그을 단어.
  final List<String> keywords;

  final bool completed;
}

enum MissionStatus { inProgress, claimable, claimed, expired }

/// 일일 미션 한 줄.
class DailyMission {
  const DailyMission({
    required this.id,
    required this.title,
    required this.progress,
    required this.target,
    required this.rewardXp,
    required this.status,
  });

  final String id;

  /// 예: `대결 1회 참여`.
  final String title;
  final int progress;
  final int target;
  final int rewardXp;
  final MissionStatus status;
}

/// 홈 맨 아래 주간 학교 랭킹 카드.
class HomeRanking {
  const HomeRanking({required this.rank, required this.change, required this.entries});

  final int? rank;

  /// 지난주 대비 순위 변동. 양수면 상승.
  final int? change;

  /// 내 위아래 순위.
  final List<HomeRankingEntry> entries;
}

class HomeRankingEntry {
  const HomeRankingEntry({required this.rank, required this.name, required this.xp, this.xpChange, this.isMe = false});

  final int rank;
  final String name;
  final int xp;
  final int? xpChange;
  final bool isMe;
}

/// 알림 한 개 (`GET /notifications`).
class NotificationEntry {
  const NotificationEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.read,
    this.route,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;

  /// 예: `55분 전`.
  final String timeLabel;
  final bool read;

  /// 눌렀을 때 이동할 앱 경로.
  final String? route;
}

/// 알림 아이콘을 고르는 종류.
enum NotificationKind { battle, morning, friend, ranking, study, notice, badge, support, account }
