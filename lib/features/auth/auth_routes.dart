import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
import 'login_screen.dart';
import 'policy_detail_screen.dart';
import 'terms_agreement_screen.dart';

final Map<String, RouteBuilder> authRoutes = {
  AppRoutes.login: (context, args) => LoginScreen(
        // TODO(server): DataGSM PKCE 로그인 → POST /auth/datagsm, nextStep에 따라 이동.
        onLogin: () => Navigator.of(context).pushNamed(AppRoutes.terms),
      ),
  AppRoutes.terms: (context, args) => TermsAgreementScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onOpenPolicy: (p) => Navigator.of(context).pushNamed(AppRoutes.policy, arguments: p),
        onSubmit: (_) => AppRouter.toMain(context),
      ),
  AppRoutes.policy: (context, args) => PolicyDetailScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onAgree: () => Navigator.of(context).pop(true),
      ),
};
