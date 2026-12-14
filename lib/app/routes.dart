import 'package:flutter/material.dart';

import '../features/auth/auth_routes.dart';
import '../features/battle/battle_routes.dart';
import '../features/home/home_routes.dart';
import '../features/my/my_routes.dart';
import '../features/ranking/ranking_routes.dart';
import '../features/social/social_routes.dart';
import '../features/support/support_routes.dart';
import '../features/teacher/teacher_routes.dart';
import '../features/review/review_routes.dart';
import '../features/study/study_routes.dart';
import '../features/word_packs/word_pack_routes.dart';
import 'main_shell.dart';

/// 경로 하나를 만드는 함수. [args]는 `pushNamed`의 `arguments`.
typedef RouteBuilder = Widget Function(BuildContext context, Object? args);

/// 화면 경로 이름.
///
/// 화면을 추가하면 이름을 여기에 두고, 기능 폴더의 `*_routes.dart`에서 화면을 만든다.
abstract final class AppRoutes {
  /// 하단 탭이 있는 메인. 인자로 처음 열 탭([MainTab])을 받는다.
  static const main = '/';

  // 인증
  /// 앱 시작. 로그인 상태를 확인하고 처음 화면으로 보낸다.
  static const start = '/start';

  /// 점검·강제 업데이트 안내. 인자: `AppBlock`.
  static const blocked = '/blocked';

  /// 인자: 로그아웃된 이유(`SignOutReason`). 있으면 안내 문구를 보여 준다.
  static const login = '/login';
  static const terms = '/terms';

  /// 인자: `PolicySummary`. 동의 화면에서 열면 `동의하기` 버튼이 붙는다.
  static const policy = '/policy';

  // 홈
  static const notifications = '/notifications';

  // 단어팩
  /// 인자: `WordPackSummary`.
  static const wordPackDetail = '/word-packs/detail';

  /// 인자: 단어팩 ID(String).
  static const wordAdd = '/word-packs/add-words';

  // 학습
  /// 인자: 단어팩 ID(String).
  static const studySetup = '/study/setup';

  /// 인자: `StudyOptions`.
  static const studyQuiz = '/study/quiz';
  static const flashcard = '/study/flashcard';
  static const studyResult = '/study/result';
  static const wrongNotes = '/study/wrong-notes';
  static const morning = '/study/morning';
  static const morningQuiz = '/study/morning/quiz';
  static const studyRecords = '/study/records';

  /// 인자: `StudyRecordSummary`.
  static const studyRecordDetail = '/study/records/detail';

  // 대결
  static const battleHistory = '/battle/history';
  static const battleCreate = '/battle/create';
  static const battleJoin = '/battle/join';
  static const battleLobby = '/battle/lobby';
  static const battlePlay = '/battle/play';
  static const battleResult = '/battle/result';

  /// 인자: `List<BattleWrongWord>`.
  static const battleWrongWords = '/battle/wrong-words';

  // 랭킹
  static const badges = '/ranking/badges';

  // 마이
  static const myStudy = '/my/study';
  static const myActivity = '/my/activity';
  static const myAccount = '/my/account';
  static const mySupport = '/my/support';
  static const settings = '/my/settings';
  static const notificationSettings = '/my/settings/notifications';
  static const devices = '/my/devices';

  // 친구·보상
  static const friends = '/social/friends';

  /// 인자: 사용자 ID(String).
  static const profile = '/social/profile';
  static const achievements = '/social/achievements';
  static const xpHistory = '/social/xp';

  // 고객센터
  static const notices = '/support/notices';

  /// 인자: 공지 ID(String).
  static const noticeDetail = '/support/notices/detail';
  static const support = '/support/help';
  static const policies = '/support/policies';

  // 교사
  /// 인자: 처음 열 탭([TeacherTab]).
  static const teacherMain = '/teacher';
  static const classSelect = '/teacher/classes';
}

/// 경로 이름으로 화면을 만든다.
///
/// 서버 연결 전 단계라 데이터가 필요한 화면에는 모두 `ViewState.loading()`을 넘긴다.
/// 서버를 연결할 때 기능별 `*_routes.dart`에서 화면별 컨트롤러를 붙인다.
abstract final class AppRouter {
  static const initialRoute = AppRoutes.start;

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = _builders[settings.name];
    if (builder == null) return null;
    return MaterialPageRoute<dynamic>(settings: settings, builder: (context) => builder(context, settings.arguments));
  }

  /// 로그인 이후 메인으로 가며 앞 화면을 모두 지운다.
  static void toMain(BuildContext context, [MainTab tab = MainTab.home]) =>
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.main, (_) => false, arguments: tab);

  /// 앞 화면을 모두 지우고 [route]로 간다.
  static void reset(BuildContext context, String route, {Object? arguments}) =>
      Navigator.of(context).pushNamedAndRemoveUntil(route, (_) => false, arguments: arguments);

  /// 하단 탭 화면.
  static final Map<MainTab, WidgetBuilder> tabs = {
    ...MainShell.defaultTabs,
    MainTab.home: homeTab,
    MainTab.wordPacks: wordPacksTab,
    MainTab.battle: battleTab,
    MainTab.ranking: rankingTab,
    MainTab.my: myTab,
  };

  static final Map<String, RouteBuilder> _builders = {
    AppRoutes.main: (context, args) => MainShell(initialTab: args is MainTab ? args : MainTab.home, tabs: tabs),
    ...authRoutes,
    ...homeRoutes,
    ...wordPackRoutes,
    ...studyRoutes,
    ...reviewRoutes,
    ...battleRoutes,
    ...rankingRoutes,
    ...myRoutes,
    ...socialRoutes,
    ...supportRoutes,
    ...teacherRoutes,
  };
}
