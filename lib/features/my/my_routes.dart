import 'package:flutter/material.dart';

import '../../app/app_services.dart';
import '../../app/routes.dart';
import '../../common/view_state.dart';
import '../../common/widgets/menu_list.dart';
import '../../design_system/design_system.dart';
import 'my_page_screen.dart';
import 'settings_screens.dart';

void _push(BuildContext context, String route) => Navigator.of(context).pushNamed(route);

/// 마이 탭.
Widget myTab(BuildContext context) => MyPageScreen(
      state: const ViewState.loading(),
      actions: MyPageActions(
        onEditProfile: () {},
        onXpHistory: () => _push(context, AppRoutes.xpHistory),
        onBadges: () => _push(context, AppRoutes.badges),
        onNotifications: () => _push(context, AppRoutes.notifications),
        onMenu: (m) => _push(context, switch (m) {
          MyMenu.study => AppRoutes.myStudy,
          MyMenu.activity => AppRoutes.myActivity,
          MyMenu.settings => AppRoutes.settings,
          MyMenu.account => AppRoutes.myAccount,
          MyMenu.support => AppRoutes.mySupport,
        }),
      ),
    );

final Map<String, RouteBuilder> myRoutes = {
  AppRoutes.myStudy: (context, args) => MyMenuScreen(title: '학습', onBack: () => Navigator.of(context).pop(), rows: [
        MenuRow(icon: AppIcons.history, title: '학습 기록·통계', onTap: () => _push(context, AppRoutes.studyRecords)),
        MenuRow(icon: AppIcons.wrongNotes, title: '오답노트', onTap: () => _push(context, AppRoutes.wrongNotes)),
        MenuRow(icon: AppIcons.sentence, title: '오늘의 문장', onTap: () => _push(context, AppRoutes.morning)),
      ]),
  AppRoutes.myActivity: (context, args) => MyMenuScreen(title: '활동', onBack: () => Navigator.of(context).pop(), rows: [
        MenuRow(icon: AppIcons.participant, title: '친구', onTap: () => _push(context, AppRoutes.friends)),
        MenuRow(icon: AppIcons.starFilled, title: '업적', onTap: () => _push(context, AppRoutes.achievements)),
        MenuRow(icon: AppIcons.lightning, title: 'XP 적립 내역', onTap: () => _push(context, AppRoutes.xpHistory)),
      ]),
  AppRoutes.myAccount: (context, args) => MyMenuScreen(title: '계정', onBack: () => Navigator.of(context).pop(), rows: [
        MenuRow(icon: AppIcons.devices, title: '로그인 기기 관리', onTap: () => _push(context, AppRoutes.devices)),
        MenuRow(icon: AppIcons.logout, title: '로그아웃', onTap: () async {
          if (!await showLogoutSheet(context) || !context.mounted) return;
          await AppServicesScope.of(context).logout();
          if (context.mounted) AppRouter.reset(context, AppRoutes.login);
        }),
        MenuRow(icon: AppIcons.deleteAccount, title: '회원 탈퇴', onTap: () => showWithdrawSheet(context)),
      ]),
  AppRoutes.mySupport: (context, args) => MyMenuScreen(title: '고객센터', onBack: () => Navigator.of(context).pop(), rows: [
        MenuRow(icon: AppIcons.notification, title: '공지사항', onTap: () => _push(context, AppRoutes.notices)),
        MenuRow(icon: AppIcons.support, title: 'FAQ · 1:1 문의', onTap: () => _push(context, AppRoutes.support)),
        MenuRow(icon: AppIcons.vocabularyBook, title: '약관 · 개인정보처리방침', onTap: () => _push(context, AppRoutes.policies)),
      ]),
  AppRoutes.settings: (context, args) => SettingsScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onChanged: (_) {},
        onNotificationSettings: () => _push(context, AppRoutes.notificationSettings),
      ),
  AppRoutes.notificationSettings: (context, args) => NotificationSettingsScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onChanged: (_) {},
      ),
  AppRoutes.devices: (context, args) => DevicesScreen(
        state: const ViewState.loading(),
        onBack: () => Navigator.of(context).pop(),
        onLogoutDevice: (d) => showDeviceLogoutSheet(context, deviceName: d.name),
        onLogoutOthers: () => showLogoutOthersSheet(context, count: 0),
      ),
};
