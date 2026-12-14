import 'package:flutter/material.dart';

/// 아이콘 모양과 Figma에서 쓰인 기본 크기.
@immutable
class AppIconData {
  const AppIconData(this.icon, this.size);

  final IconData icon;

  /// Figma 아이콘 이름 뒤의 숫자(예: `Volume/18`). 정사각형 기준 px.
  final double size;
}

/// Figma "Wordmate / 04 · Icons & Brand"의 실사용 아이콘.
///
/// Figma 파일은 내보내기가 막혀 있어 원본 벡터 대신 모양이 가장 가까운
/// Material Rounded 아이콘으로 대응했다. 원본 SVG를 받으면 이 파일의 [IconData]만
/// 교체하면 되고, 화면 코드는 바꿀 필요가 없다.
///
/// 이름은 Figma 이름을 camelCase로 바꾼 것이다. 같은 모양이 여러 크기로 쓰인 경우
/// 가장 많이 쓰인 크기를 기본으로 두고, 필요하면 [AppIcon.size]로 바꾼다.
abstract final class AppIcons {
  // 공통 · 이동
  static const arrowLeft = AppIconData(Icons.arrow_back_rounded, 22);
  static const arrowRight = AppIconData(Icons.arrow_forward_rounded, 16);
  static const chevronRight = AppIconData(Icons.chevron_right_rounded, 18);
  static const chevronDown = AppIconData(Icons.keyboard_arrow_down_rounded, 16);
  static const previousMonth = AppIconData(Icons.chevron_left_rounded, 18);
  static const close = AppIconData(Icons.close_rounded, 14);
  static const closeSelection = AppIconData(Icons.close_rounded, 16);
  static const check = AppIconData(Icons.check_rounded, 14);
  static const plus = AppIconData(Icons.add_rounded, 16);
  static const search = AppIconData(Icons.search_rounded, 18);
  static const copy = AppIconData(Icons.content_copy_rounded, 16);
  static const share = AppIconData(Icons.ios_share_rounded, 16);
  static const time = AppIconData(Icons.schedule_rounded, 18);
  static const answer = AppIconData(Icons.subdirectory_arrow_right_rounded, 12);
  static const closeLarge = AppIconData(Icons.close_rounded, 22);
  static const edit = AppIconData(Icons.edit_rounded, 20);
  static const delete = AppIconData(Icons.delete_rounded, 20);
  static const report = AppIconData(Icons.report_gmailerrorred_rounded, 20);
  static const camera = AppIconData(Icons.photo_camera_rounded, 14);
  static const fileImport = AppIconData(Icons.upload_file_rounded, 14);
  static const linkShare = AppIconData(Icons.ios_share_rounded, 14);

  // 알림 · 계정
  static const notification = AppIconData(Icons.notifications_none_rounded, 22);
  static const notificationEmpty = AppIconData(Icons.notifications_off_outlined, 26);
  static const login = AppIconData(Icons.login_rounded, 16);
  static const logout = AppIconData(Icons.logout_rounded, 22);
  static const profile = AppIconData(Icons.person_outline_rounded, 18);
  static const editProfile = AppIconData(Icons.edit_rounded, 14);
  static const appearance = AppIconData(Icons.palette_outlined, 22);
  static const rankingVisibility = AppIconData(Icons.visibility_outlined, 22);
  static const devices = AppIconData(Icons.devices_rounded, 22);
  static const desktop = AppIconData(Icons.desktop_windows_outlined, 24);
  static const mobile = AppIconData(Icons.smartphone_rounded, 24);
  static const deleteAccount = AppIconData(Icons.person_off_outlined, 22);
  static const notice = AppIconData(Icons.campaign_outlined, 22);
  static const support = AppIconData(Icons.support_agent_rounded, 22);

  // 아바타 (크기만 다른 같은 모양)
  static const avatar = AppIconData(Icons.person_rounded, 19);
  static const participant = AppIconData(Icons.person_rounded, 20);
  static const rankingAvatar = AppIconData(Icons.person_rounded, 25);
  static const podiumAvatar = AppIconData(Icons.person_rounded, 35);
  static const profileAvatar = AppIconData(Icons.person_rounded, 54);

  // 학습
  static const volume = AppIconData(Icons.volume_up_rounded, 18);
  static const vocabularyBook = AppIconData(Icons.menu_book_rounded, 22);
  static const reviewBook = AppIconData(Icons.auto_stories_rounded, 24);
  static const wrongNotes = AppIconData(Icons.edit_note_rounded, 24);
  static const sentence = AppIconData(Icons.format_quote_rounded, 18);
  static const history = AppIconData(Icons.history_rounded, 18);
  static const flashcards = AppIconData(Icons.style_rounded, 24);
  static const multipleChoice = AppIconData(Icons.checklist_rounded, 24);
  static const keyboard = AppIconData(Icons.keyboard_rounded, 24);
  static const pause = AppIconData(Icons.pause_rounded, 22);
  static const reviewAgain = AppIconData(Icons.replay_rounded, 16);
  static const translate = AppIconData(Icons.translate_rounded, 16);
  static const saveWord = AppIconData(Icons.bookmark_add_rounded, 16);
  static const graduateWord = AppIconData(Icons.school_rounded, 16);
  static const graduated = AppIconData(Icons.school_rounded, 14);
  static const completed = AppIconData(Icons.check_circle_rounded, 12);
  static const quizComplete = AppIconData(Icons.task_alt_rounded, 44);

  // 즐겨찾기
  static const starOutline = AppIconData(Icons.star_border_rounded, 18);
  static const starFilled = AppIconData(Icons.star_rounded, 18);
  static const starSmall = AppIconData(Icons.star_rounded, 14);

  // 대결 · 랭킹
  static const lightning = AppIconData(Icons.bolt_rounded, 22);
  static const trophy = AppIconData(Icons.emoji_events_rounded, 22);
  static const winner = AppIconData(Icons.workspace_premium_rounded, 40);
  static const levelBadge = AppIconData(Icons.military_tech_rounded, 16);
  static const rankUp = AppIconData(Icons.arrow_drop_up_rounded, 18);
  static const rankDown = AppIconData(Icons.arrow_drop_down_rounded, 18);
  static const quickBattle = AppIconData(Icons.sports_esports_rounded, 22);
  static const createRoom = AppIconData(Icons.add_box_rounded, 22);
  static const joinCode = AppIconData(Icons.pin_rounded, 22);
  static const participantLarge = AppIconData(Icons.person_rounded, 32);
  static const removeParticipant = AppIconData(Icons.person_remove_rounded, 16);
  static const emptySeat = AppIconData(Icons.person_add_alt_rounded, 24);
  static const joinWithCode = AppIconData(Icons.people_alt_rounded, 18);
  static const practice = AppIconData(Icons.gps_fixed_rounded, 20);
  static const streak = AppIconData(Icons.local_fire_department_rounded, 14);

  // 보상 (Figma `App/Icons (new)`)
  static const medal = AppIconData(Icons.military_tech_rounded, 20);
  static const xpBook = AppIconData(Icons.menu_book_rounded, 16);
}

/// [AppIconData]를 Figma 기본 크기로 그리는 아이콘.
class AppIcon extends StatelessWidget {
  const AppIcon(this.data, {super.key, this.size, this.color, this.semanticLabel});

  final AppIconData data;

  /// 지정하지 않으면 Figma 기본 크기.
  final double? size;

  /// 지정하지 않으면 주변 [IconTheme] 색.
  final Color? color;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(data.icon, size: size ?? data.size, color: color, semanticLabel: semanticLabel);
  }
}
