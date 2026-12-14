import '../../design_system/design_system.dart';

/// 마이페이지 데이터 (`GET /users/me` + 요약).
class MyPageData {
  const MyPageData({
    required this.name,
    required this.affiliation,
    required this.level,
    required this.tierName,
    required this.levelProgress,
    required this.totalXp,
    required this.xpToNextTier,
    required this.nextTierName,
    required this.streakDays,
    required this.weeklyRank,
    required this.battleWins,
    required this.badgeCounts,
    required this.recentBadges,
    this.representativeBadge,
    this.receivedFriendRequests = 0,
    this.achieved = 0,
    this.achievementTotal = 0,
    this.wrongNoteCount = 0,
    this.deviceCount = 0,
    this.hasNewNotice = false,
  });

  final String name;

  /// 예: `2학년 2반 15번`.
  final String affiliation;

  /// 예: `10월 5주차 주간 상위 10%`.
  final ({AppMedal medal, String title})? representativeBadge;

  final int level;
  final String tierName;
  final double levelProgress;
  final int totalXp;
  final int xpToNextTier;
  final String nextTierName;
  final int streakDays;
  final int? weeklyRank;
  final int battleWins;

  final Map<AppMedal, int> badgeCounts;

  /// 최근 배지 몇 개.
  final List<({AppMedal medal, String title, String subtitle, bool representative})> recentBadges;

  // 메뉴 오른쪽 값
  final int receivedFriendRequests;
  final int achieved;
  final int achievementTotal;
  final int wrongNoteCount;
  final int deviceCount;
  final bool hasNewNotice;

  int get badgeTotal => badgeCounts.values.fold(0, (a, b) => a + b);
}

enum ThemeSetting {
  light('라이트'),
  dark('다크'),
  system('시스템');

  const ThemeSetting(this.label);

  final String label;
}

enum FontSizeSetting {
  small('작게'),
  normal('보통'),
  large('크게');

  const FontSizeSetting(this.label);

  final String label;
}

/// 설정 화면 값.
class AppSettings {
  const AppSettings({
    required this.rankingPublic,
    required this.theme,
    required this.fontSize,
    required this.soundEffects,
    required this.vibration,
    required this.reminderLabel,
    required this.appVersion,
    required this.latestVersion,
  });

  final bool rankingPublic;
  final ThemeSetting theme;
  final FontSizeSetting fontSize;
  final bool soundEffects;
  final bool vibration;

  /// 알림 설정 줄 오른쪽. 예: `리마인더 20:00`.
  final String reminderLabel;
  final String appVersion;
  final bool latestVersion;

  AppSettings copyWith({bool? rankingPublic, ThemeSetting? theme, FontSizeSetting? fontSize, bool? soundEffects, bool? vibration}) =>
      AppSettings(
        rankingPublic: rankingPublic ?? this.rankingPublic,
        theme: theme ?? this.theme,
        fontSize: fontSize ?? this.fontSize,
        soundEffects: soundEffects ?? this.soundEffects,
        vibration: vibration ?? this.vibration,
        reminderLabel: reminderLabel,
        appVersion: appVersion,
        latestVersion: latestVersion,
      );
}

/// 알림 종류 (`NOTIFICATION_CATEGORY`).
enum NotificationCategory {
  studyReminder('학습 리마인더', '정한 시간에 오늘 학습을 알려 줘요'),
  morning('오늘의 문장', '매일 아침 새 문장이 올라오면 알려 줘요'),
  battle('대결·랭킹', '대결 초대, 순위 하락, 주간 랭킹 마감 결과'),
  friend('친구', '친구 요청, 업적 달성'),
  notice('공지', '점검·업데이트·이벤트 공지');

  const NotificationCategory(this.label, this.description);

  final String label;
  final String description;
}

/// 알림 설정 (`GET /notifications/settings`).
class NotificationSettings {
  const NotificationSettings({required this.enabled, required this.reminderTime, required this.reminderDays});

  final Set<NotificationCategory> enabled;
  final TimeOfDayValue reminderTime;

  /// 1=월 … 7=일.
  final Set<int> reminderDays;
}

/// Flutter `TimeOfDay`에 기대지 않는 시각 값 (서버 `HH:mm`).
class TimeOfDayValue {
  const TimeOfDayValue(this.hour, this.minute);

  final int hour;
  final int minute;

  /// 예: `오후 08:00`.
  String get label {
    final pm = hour >= 12;
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '${pm ? '오후' : '오전'} ${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

/// 로그인한 기기.
class DeviceSession {
  const DeviceSession({required this.id, required this.name, required this.detail, required this.current, required this.desktop});

  final String id;

  /// 예: `iPhone 15 · WORD MATE 앱`.
  final String name;

  /// 예: `iOS · 마지막 접속 10시간 전`.
  final String detail;
  final bool current;
  final bool desktop;
}
