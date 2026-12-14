import 'package:flutter/material.dart';

import '../../api/auth_session.dart';
import '../../app/api_loader.dart';
import '../../app/app_services.dart';
import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../app_status/app_blocked_screen.dart';
import '../app_status/app_status.dart';
import 'login_screen.dart';
import 'policy_detail_screen.dart';
import 'start_destination.dart';
import 'startup_screen.dart';
import 'terms_agreement_screen.dart';
import 'terms_models.dart';

/// 로그인 화면에 보여 줄 로그아웃 안내. 사용자가 직접 로그아웃했으면 없다.
String? signOutMessage(SignOutReason? reason) => switch (reason) {
      SignOutReason.sessionExpired => '로그인이 만료됐어요. 다시 로그인해 주세요.',
      SignOutReason.refreshReused => '보안을 위해 로그아웃됐어요. 다시 로그인해 주세요.',
      SignOutReason.userRequested || null => null,
    };

/// [destination] 화면으로 가며 앞 화면을 모두 지운다.
void goToStartDestination(BuildContext context, StartDestination destination) => switch (destination) {
      StartDestination.login => AppRouter.reset(context, AppRoutes.login),
      StartDestination.terms => AppRouter.reset(context, AppRoutes.terms),
      StartDestination.teacherClassSelect => AppRouter.reset(context, AppRoutes.classSelect),
      StartDestination.teacherMain => AppRouter.reset(context, AppRoutes.teacherMain),
      StartDestination.studentMain => AppRouter.toMain(context),
    };

final Map<String, RouteBuilder> authRoutes = {
  AppRoutes.start: (context, args) {
    final services = AppServicesScope.of(context);
    return StartupScreen(
      checkStatus: () => fetchAppStatus(services.api),
      onBlocked: services.reportBlock,
      onUpdateRecommended: (storeUrl) async {
        if (await showUpdateRecommendedSheet(context)) await services.openStore(storeUrl);
      },
      resolve: () => resolveStartDestination(services.session, services.api),
      onResolved: (destination) => goToStartDestination(context, destination),
    );
  },
  AppRoutes.blocked: (context, args) {
    final services = AppServicesScope.of(context);
    final block = args is AppBlock ? args : const MaintenanceBlock();
    return AppBlockedScreen(
      block: block,
      onRetry: () {
        services.clearBlock();
        AppRouter.reset(context, AppRoutes.start);
      },
      onUpdate: () => services.openStore(block is UpdateRequiredBlock ? block.storeUrl : null),
    );
  },
  AppRoutes.login: (context, args) => LoginScreen(
        errorMessage: signOutMessage(args is SignOutReason ? args : null),
        // TODO(server): DataGSM PKCE 로그인 → POST /auth/datagsm, nextStep에 따라 이동.
        onLogin: () => Navigator.of(context).pushNamed(AppRoutes.terms),
      ),
  AppRoutes.terms: (context, args) => TermsAgreementScreen(
        state: const ViewState.loading(),
        onBack: Navigator.of(context).canPop() ? () => Navigator.of(context).pop() : null,
        onOpenPolicy: (p) => Navigator.of(context).pushNamed(AppRoutes.policy, arguments: p),
        onSubmit: (_) => AppRouter.toMain(context),
      ),
  AppRoutes.policy: (context, args) {
    final type = args is PolicySummary ? args.id : appPolicies.first.id;
    return ApiLoader<PolicyDocument>(
      load: (api) => fetchPolicy(api, type),
      builder: (context, state, reload) => PolicyDetailScreen(
        state: state,
        onRetry: reload,
        onBack: () => Navigator.of(context).pop(),
        onAgree: () => Navigator.of(context).pop(true),
      ),
    );
  },
};
