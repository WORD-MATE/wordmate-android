import 'dart:async';

import 'package:flutter/material.dart';

import '../api/auth_session.dart';
import '../features/app_status/app_status.dart';
import '../design_system/design_system.dart';
import 'app_services.dart';
import 'routes.dart';

class WordMateApp extends StatefulWidget {
  const WordMateApp({super.key, required this.services, this.initialRoute = AppRouter.initialRoute});

  /// 서버 연결. 하위 위젯은 [AppServicesScope.of]로 꺼낸다.
  final AppServices services;

  final String initialRoute;

  @override
  State<WordMateApp> createState() => _WordMateAppState();
}

class _WordMateAppState extends State<WordMateApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  StreamSubscription<SignOutReason>? _signedOut;
  StreamSubscription<AppBlock>? _blocks;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(WordMateApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.services != widget.services) _listen();
  }

  void _listen() {
    _signedOut?.cancel();
    _blocks?.cancel();
    _signedOut = widget.services.session.signedOut.listen(_onSignedOut);
    _blocks = widget.services.blocks.listen(_onBlocked);
  }

  /// 토큰 만료 등으로 강제 로그아웃되면 어느 화면에 있든 로그인 화면으로 보낸다.
  /// 사용자가 직접 로그아웃한 경우는 그 화면이 이동을 맡는다.
  void _onSignedOut(SignOutReason reason) {
    if (reason == SignOutReason.userRequested) return;
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false, arguments: reason);
  }

  /// 점검·강제 업데이트면 어느 화면에서든 안내 화면만 남긴다.
  void _onBlocked(AppBlock block) =>
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(AppRoutes.blocked, (_) => false, arguments: block);

  @override
  void dispose() {
    _signedOut?.cancel();
    _blocks?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppServicesScope(
      services: widget.services,
      child: MaterialApp(
        title: 'WORD MATE',
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: buildAppTheme(),
        initialRoute: widget.initialRoute,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
