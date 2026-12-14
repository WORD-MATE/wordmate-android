import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../design_system/design_system.dart';
import 'routes.dart';

class WordMateApp extends StatelessWidget {
  const WordMateApp({super.key, required this.config, this.initialRoute = AppRouter.initialRoute});

  /// 빌드 설정. 하위 위젯은 [AppConfig.of]로 꺼낸다.
  final AppConfig config;

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return AppConfigScope(
      config: config,
      child: MaterialApp(
        title: 'WORD MATE',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        initialRoute: initialRoute,
        onGenerateRoute: AppRouter.onGenerateRoute,
      ),
    );
  }
}
