import 'package:flutter/material.dart';

import '../../app/api_loader.dart';
import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../auth/terms_models.dart';
import 'support_models.dart';
import 'support_screens.dart';

final Map<String, RouteBuilder> supportRoutes = {
  AppRoutes.notices: (context, args) => NoticesScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onOpen: (n) => Navigator.of(context).pushNamed(AppRoutes.noticeDetail, arguments: n.id),
      ),
  AppRoutes.noticeDetail: (context, args) => NoticeDetailScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
      ),
  AppRoutes.support: (context, args) => ApiLoader<List<FaqEntry>>(
        load: fetchFaqs,
        builder: (context, faqs, reload) => SupportScreen(
          faqs: faqs,
          // TODO(server): 1:1 문의는 로그인이 필요하다. GET /inquiries · POST /inquiries.
          inquiries: const ViewState.loading(),
          onRetry: reload,
          onBack: () => Navigator.of(context).pop(),
          onSubmit: (_) {},
        ),
      ),
  AppRoutes.policies: (context, args) => PoliciesScreen(
        state: const ViewState.data(appPolicies),
        onBack: () => Navigator.of(context).pop(),
        onOpen: (p) => Navigator.of(context).pushNamed(AppRoutes.policy, arguments: p),
      ),
};
