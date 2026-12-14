import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../api/auth_session.dart';
import '../config/app_config.dart';
import '../features/app_status/app_status.dart';

/// 앱 전체가 함께 쓰는 서버 연결 객체.
///
/// `main.dart`에서 한 번 만들어 [AppServicesScope]로 넣고, 화면에서는 [AppServicesScope.of]로 꺼낸다.
class AppServices {
  AppServices({required this.config, required this.session, required this.api, Future<bool> Function(Uri url)? openUrl})
      : openUrl = openUrl ?? ((url) => launchUrl(url, mode: LaunchMode.externalApplication));

  /// 실제 앱에서 쓰는 구성. 테스트에서는 [store]·[httpClient]·[openUrl]을 바꿔 끼운다.
  factory AppServices.create(
    AppConfig config, {
    TokenStore? store,
    http.Client? httpClient,
    Future<bool> Function(Uri url)? openUrl,
  }) {
    final session = AuthSession(store ?? SecureTokenStore());
    late final AppServices services;
    final api = ApiClient(
      config: config,
      auth: session,
      httpClient: httpClient,
      onServerError: (error) => services.reportServerError(error),
    );
    return services = AppServices(config: config, session: session, api: api, openUrl: openUrl);
  }

  final AppConfig config;
  final AuthSession session;
  final ApiClient api;

  /// 바깥 앱(스토어 등)으로 주소를 연다.
  final Future<bool> Function(Uri url) openUrl;

  final _blocks = StreamController<AppBlock>.broadcast();
  AppBlock? _currentBlock;

  /// 점검·강제 업데이트로 앱이 막힐 때 보낸다. 앱은 이걸 듣고 안내 화면으로 보낸다.
  /// 여러 요청이 한꺼번에 막혀도 [clearBlock] 전까지는 한 번만 보낸다.
  Stream<AppBlock> get blocks => _blocks.stream;

  /// 지금 앱을 막고 있는 상태.
  AppBlock? get currentBlock => _currentBlock;

  /// 서버 오류가 점검·강제 업데이트면 [blocks]로 알린다. `ApiClient`가 부른다.
  void reportServerError(ServerException error) {
    final block = AppBlock.fromServerError(error);
    if (block != null) reportBlock(block);
  }

  void reportBlock(AppBlock block) {
    if (_currentBlock != null) return;
    _currentBlock = block;
    _blocks.add(block);
  }

  /// 안내 화면에서 다시 확인하러 갈 때 부른다.
  void clearBlock() => _currentBlock = null;

  /// 스토어를 연다. 서버가 주소를 주지 않았으면 Play 스토어의 앱 페이지.
  Future<void> openStore(String? storeUrl) async {
    final url = Uri.tryParse(storeUrl ?? '');
    await openUrl(url != null && url.hasScheme ? url : Uri.parse(playStoreUrl));
  }

  static const playStoreUrl = 'https://play.google.com/store/apps/details?id=com.wordmate.android';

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

  void dispose() {
    _blocks.close();
    session.dispose();
  }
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
