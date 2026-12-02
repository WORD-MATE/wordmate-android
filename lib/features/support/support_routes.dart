import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../common/view_state.dart';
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
  AppRoutes.support: (context, args) => SupportScreen(
        faqs: const ViewState.loading(),
        inquiries: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onSubmit: (_) {},
      ),
  AppRoutes.policies: (context, args) => PoliciesScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onOpen: (p) => Navigator.of(context).pushNamed(AppRoutes.policy, arguments: p),
      ),
};
