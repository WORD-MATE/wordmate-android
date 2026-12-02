import 'package:flutter/material.dart';

import '../common/view_state.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/policy_detail_screen.dart';
import '../features/auth/terms_agreement_screen.dart';
import '../features/auth/terms_models.dart';
import '../features/home/home_screen.dart';
import '../features/home/notifications_screen.dart';
import 'main_shell.dart';

/// 화면 경로 이름.
///
/// 화면을 추가하면 이름을 여기에 두고 [AppRouter.onGenerateRoute]에 연결한다.
abstract final class AppRoutes {
  /// 하단 탭이 있는 메인. 인자로 처음 열 탭([MainTab])을 받는다.
  static const main = '/';

  static const login = '/login';
  static const terms = '/terms';

  /// 인자: [PolicySummary]. 동의 화면에서 열면 `동의하기` 버튼이 붙는다.
  static const policy = '/policy';

  static const notifications = '/notifications';
}

/// 경로 이름으로 화면을 만든다.
///
/// 서버 연결 전 단계라 데이터가 필요한 화면에는 모두 `ViewState.loading()`을 넘긴다.
/// 서버를 연결할 때 이곳에서 화면별 컨트롤러를 붙인다.
abstract final class AppRouter {
  static const initialRoute = AppRoutes.login;

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = _builders[settings.name];
    if (builder == null) return null;
    return MaterialPageRoute<dynamic>(settings: settings, builder: (context) => builder(context, settings.arguments));
  }

  static void _toMain(BuildContext context, [MainTab tab = MainTab.home]) =>
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.main, (_) => false, arguments: tab);


  /// 메인 홈 탭. 이동은 연결하고 데이터는 서버 연결 전이라 로딩 상태.
  static Widget _homeTab(BuildContext context) => HomeScreen(
        state: const ViewState.loading(),
        actions: HomeActions(
          onNotifications: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
          onStudy: () => MainShell.selectTab(context, MainTab.wordPacks),
          onBattle: () => MainShell.selectTab(context, MainTab.battle),
          onReview: () {},
          onWrongNotes: () {},
          onContinueStudy: (_) {},
          onAllPacks: () => MainShell.selectTab(context, MainTab.wordPacks),
          onMorningQuiz: () {},
          onClaimMission: (_) {},
          onRanking: () => MainShell.selectTab(context, MainTab.ranking),
        ),
      );
  static final Map<String, Widget Function(BuildContext context, Object? args)> _builders = {
    AppRoutes.main: (context, args) => MainShell(
          initialTab: args is MainTab ? args : MainTab.home,
          tabs: {...MainShell.defaultTabs, MainTab.home: _homeTab},
        ),

    // 홈
    AppRoutes.notifications: (context, args) => NotificationsScreen(
          state: const ViewState.loading(),
          onBack: () => Navigator.of(context).pop(),
          onOpen: (_) {},
          onReadAll: () {},
          onSettings: () {},
        ),

    // 인증
    AppRoutes.login: (context, args) => LoginScreen(
          // TODO(server): DataGSM PKCE 로그인 → POST /auth/datagsm, nextStep에 따라 이동.
          onLogin: () => Navigator.of(context).pushNamed(AppRoutes.terms),
        ),
    AppRoutes.terms: (context, args) => TermsAgreementScreen(
          state: const ViewState.loading(),
          onBack: () => Navigator.of(context).pop(),
          onOpenPolicy: (p) => Navigator.of(context).pushNamed(AppRoutes.policy, arguments: p),
          onSubmit: (_) => _toMain(context),
        ),
    AppRoutes.policy: (context, args) => PolicyDetailScreen(
          state: const ViewState.loading(),
          onBack: () => Navigator.of(context).pop(),
          onAgree: () => Navigator.of(context).pop(true),
        ),
  };
}
