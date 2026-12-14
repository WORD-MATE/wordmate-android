import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'app/app.dart';
import 'app/app_services.dart';
import 'config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final info = await PackageInfo.fromPlatform();
  final config = AppConfig.fromEnvironment(appVersion: info.version);
  runApp(WordMateApp(services: AppServices.create(config)));
}
