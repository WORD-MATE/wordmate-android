import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/config/app_config.dart';

void main() {
  group('AppConfig.resolve', () {
    test('dev에서 서버 주소를 비우면 에뮬레이터 기본 주소를 쓴다', () {
      final config = AppConfig.resolve(appEnv: '', apiBaseUrl: '', appVersion: '1.0.0');
      expect(config.environment, AppEnvironment.dev);
      expect(config.apiBaseUrl, AppConfig.devDefaultApiBaseUrl);
      expect(config.isDev, isTrue);
    });

    test('끝의 / 를 지우고 앞뒤 공백을 정리한다', () {
      final config = AppConfig.resolve(
        appEnv: 'prod',
        apiBaseUrl: ' https://api.example.com/// ',
        appVersion: '1.2.0',
        dataGsmClientId: ' client ',
        dataGsmRedirectUri: ' wordmate://oauth ',
      );
      expect(config.environment, AppEnvironment.prod);
      expect(config.apiBaseUrl, 'https://api.example.com');
      expect(config.appVersion, '1.2.0');
      expect(config.dataGsmClientId, 'client');
      expect(config.dataGsmRedirectUri, 'wordmate://oauth');
    });

    test('prod에서 서버 주소가 없으면 실패한다', () {
      expect(
        () => AppConfig.resolve(appEnv: 'prod', apiBaseUrl: '', appVersion: '1.0.0'),
        throwsStateError,
      );
    });

    test('prod에서 http 주소는 실패한다', () {
      expect(
        () => AppConfig.resolve(appEnv: 'prod', apiBaseUrl: 'http://api.example.com', appVersion: '1.0.0'),
        throwsStateError,
      );
    });

    test('주소 형식이 틀리면 실패한다', () {
      for (final url in ['api.example.com', 'ftp://api.example.com', 'http://']) {
        expect(
          () => AppConfig.resolve(appEnv: 'dev', apiBaseUrl: url, appVersion: '1.0.0'),
          throwsStateError,
          reason: url,
        );
      }
    });

    test('APP_ENV는 dev·prod만 받는다 (대소문자 무시)', () {
      expect(AppConfig.resolve(appEnv: 'DEV', apiBaseUrl: '', appVersion: '1').environment, AppEnvironment.dev);
      expect(
        () => AppConfig.resolve(appEnv: 'staging', apiBaseUrl: '', appVersion: '1'),
        throwsArgumentError,
      );
    });
  });

  testWidgets('AppConfig.of는 AppConfigScope의 설정을 꺼낸다', (tester) async {
    const config = AppConfig(environment: AppEnvironment.dev, apiBaseUrl: 'http://localhost', appVersion: '1.0.0');
    AppConfig? found;
    await tester.pumpWidget(AppConfigScope(
      config: config,
      child: Builder(builder: (context) {
        found = AppConfig.of(context);
        return const SizedBox();
      }),
    ));
    expect(found, config);
  });
}
