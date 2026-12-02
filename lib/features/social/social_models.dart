import '../../design_system/design_system.dart';

/// 친구 목록의 사람 한 명.
class FriendUser {
  const FriendUser({required this.userId, required this.name, required this.subtitle});

  final String userId;
  final String name;

  /// 예: `2학년 2반 · Lv.23 골드`, `2학년 2반 · 2시간 전 요청`.
  final String subtitle;
}

/// 친구 화면 데이터 (`GET /friends`, `/friends/requests`, `/blocks`).
class FriendsData {
  const FriendsData({required this.friends, required this.received, required this.sent, required this.blocked});

  final List<FriendUser> friends;
  final List<FriendUser> received;
  final List<FriendUser> sent;
  final List<FriendUser> blocked;
}

/// 검색 결과 한 줄과 나와의 관계.
enum FriendRelation { none, friend, sent, received, blocked }

class FriendSearchResult {
  const FriendSearchResult({required this.user, required this.relation});

  final FriendUser user;
  final FriendRelation relation;
}

/// 프로필 (`GET /users/{userId}`).
class UserProfile {
  const UserProfile({
    required this.userId,
    required this.name,
    required this.subtitle,
    required this.relation,
    this.representativeBadge,
    this.achievements = const [],
    this.schoolRank,
    this.weeklyXp,
  });

  final String userId;
  final String name;

  /// 예: `1학년 3반 · Lv.23 골드`.
  final String subtitle;
  final FriendRelation relation;
  final ({AppMedal medal, String title})? representativeBadge;

  /// 받은 업적 이름.
  final List<String> achievements;
  final int? schoolRank;
  final int? weeklyXp;
}

/// 업적 하나 (`GET /badges/achievements`).
class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.current,
    required this.goal,
    this.achievedOn,
  });

  final String id;
  final String title;
  final String description;

  /// 예: `학습`, `대결`, `오늘의 문장`.
  final String category;
  final int current;
  final int goal;

  /// 예: `11.02 달성`.
  final String? achievedOn;

  bool get achieved => current >= goal;
}

/// XP 내역 거르기.
enum XpSource {
  all('전체'),
  study('학습'),
  battle('대결'),
  morning('오늘의 문장'),
  mission('미션');

  const XpSource(this.label);

  final String label;
}

/// XP 적립 한 건.
class XpEntry {
  const XpEntry({required this.title, required this.subtitle, required this.xp, required this.source});

  final String title;

  /// 예: `학습 · 07:40`.
  final String subtitle;
  final int xp;
  final XpSource source;
}

/// 하루 묶음.
class XpDay {
  const XpDay({required this.dateLabel, required this.entries});

  /// 예: `오늘 · 11월 8일`.
  final String dateLabel;
  final List<XpEntry> entries;

  int get total => entries.fold(0, (a, e) => a + e.xp);
}

/// XP 적립 내역 화면 데이터.
class XpHistoryData {
  const XpHistoryData({required this.totalXp, required this.todayXp, required this.dailyCap, required this.days});

  final int totalXp;
  final int todayXp;
  final int dailyCap;
  final List<XpDay> days;
}
