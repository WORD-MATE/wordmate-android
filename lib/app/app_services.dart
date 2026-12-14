import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/auth_session.dart';
import '../config/app_config.dart';

/// 앱 전체가 함께 쓰는 서버 연결 객체.
///
/// `main.dart`에서 한 번 만들어 [AppServicesScope]로 넣고, 화면에서는 [AppServicesScope.of]로 꺼낸다.
class AppServices {
  AppServices({required this.config, required this.session, required this.api});

  /// 실제 앱에서 쓰는 구성. 테스트에서는 [store]·[httpClient]를 바꿔 끼운다.
  factory AppServices.create(AppConfig config, {TokenStore? store, http.Client? httpClient}) {
    final session = AuthSession(store ?? SecureTokenStore());
    return AppServices(
      config: config,
      session: session,
      api: ApiClient(config: config, auth: session, httpClient: httpClient),
    );
  }

  final AppConfig config;
  final AuthSession session;
  final ApiClient api;

  /// 사용자가 누른 로그아웃.
  ///
  /// 서버에 리프레시 토큰을 무효로 해 달라고 보내고, 실패해도(오프라인 등) 이 기기의 토큰은 지운다.
  Future<void> logout() async {
    final tokens = session.tokens;
    if (tokens == null) return;
    try {
      await api.send('POST', '/auth/logout', body: {'refreshToken': tokens.refreshToken}, authenticated: false);
    } on ApiException {
      // 서버 토큰은 30일 뒤 만료된다. 기기에서는 지금 지운다.
    }
    await session.signOut(SignOutReason.userRequested);
  }

  void dispose() => session.dispose();
}

/// [AppServices]를 하위 위젯에 넘긴다. [AppConfigScope]도 함께 넣는다.
class AppServicesScope extends InheritedWidget {
  AppServicesScope({super.key, required this.services, required Widget child})
      : super(child: AppConfigScope(config: services.config, child: child));

  final AppServices services;

  static AppServices of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppServicesScope>();
    assert(scope != null, 'AppServicesScope가 위젯 트리에 없습니다.');
    return scope!.services;
  }

  @override
  bool updateShouldNotify(AppServicesScope oldWidget) => services != oldWidget.services;
}
