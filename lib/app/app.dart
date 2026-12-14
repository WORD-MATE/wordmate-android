import 'package:flutter/material.dart';

import '../design_system/design_system.dart';
import 'routes.dart';

class WordMateApp extends StatelessWidget {
  const WordMateApp({super.key, this.initialRoute = AppRouter.initialRoute});

  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WORD MATE',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: initialRoute,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
