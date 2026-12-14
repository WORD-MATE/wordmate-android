import 'package:flutter/widgets.dart';

/// 앱이 붙는 서버 환경.
enum AppEnvironment {
  dev,
  prod;

  static AppEnvironment parse(String value) => switch (value.trim().toLowerCase()) {
        '' || 'dev' => AppEnvironment.dev,
        'prod' => AppEnvironment.prod,
        _ => throw ArgumentError.value(value, 'APP_ENV', 'dev 또는 prod만 쓸 수 있습니다'),
      };
}

/// 빌드할 때 넣는 설정.
///
/// 값은 `--dart-define-from-file=config/dev.json`(또는 `--dart-define=키=값`)으로 넣는다.
///
/// | 키 | 설명 |
/// | --- | --- |
/// | `APP_ENV` | `dev`(기본) / `prod` |
/// | `API_BASE_URL` | 서버 주소. dev에서 비우면 [devDefaultApiBaseUrl], prod에서는 필수 |
/// | `DATAGSM_CLIENT_ID` | DataGSM OAuth 클라이언트 ID |
/// | `DATAGSM_REDIRECT_URI` | DataGSM 로그인 뒤 돌아올 주소. 서버의 `DATAGSM_REDIRECT_URIS`에 있어야 한다 |
///
/// 앱 버전([appVersion])은 빌드 값이 아니라 `pubspec.yaml`의 `version`을 실행 중에 읽는다.
@immutable
class AppConfig {
  const AppConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.appVersion,
    this.dataGsmClientId = '',
    this.dataGsmRedirectUri = '',
  });

  /// dev에서 서버 주소를 비웠을 때 쓰는 값. 안드로이드 에뮬레이터에서 PC의 `localhost:3000`.
  static const devDefaultApiBaseUrl = 'http://10.0.2.2:3000';

  /// 빌드 값(`--dart-define`)으로 만든다. [appVersion]은 `package_info_plus`로 읽은 값.
  ///
  /// prod인데 `API_BASE_URL`이 없거나, 주소 형식이 틀리면 [StateError].
  factory AppConfig.fromEnvironment({required String appVersion}) => AppConfig.resolve(
        appEnv: const String.fromEnvironment('APP_ENV'),
        apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
        dataGsmClientId: const String.fromEnvironment('DATAGSM_CLIENT_ID'),
        dataGsmRedirectUri: const String.fromEnvironment('DATAGSM_REDIRECT_URI'),
        appVersion: appVersion,
      );

  /// 문자열 값으로 설정을 만들고 검사한다. [AppConfig.fromEnvironment]와 테스트가 쓴다.
  factory AppConfig.resolve({
    required String appEnv,
    required String apiBaseUrl,
    required String appVersion,
    String dataGsmClientId = '',
    String dataGsmRedirectUri = '',
  }) {
    final environment = AppEnvironment.parse(appEnv);
    var baseUrl = apiBaseUrl.trim();
    if (baseUrl.isEmpty) {
      if (environment == AppEnvironment.prod) {
        throw StateError('prod 빌드에는 API_BASE_URL이 필요합니다.');
      }
      baseUrl = devDefaultApiBaseUrl;
    }
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || uri.host.isEmpty || !(uri.isScheme('http') || uri.isScheme('https'))) {
      throw StateError('API_BASE_URL 형식이 틀렸습니다: $baseUrl');
    }
    if (environment == AppEnvironment.prod && !uri.isScheme('https')) {
      throw StateError('prod 빌드의 API_BASE_URL은 https여야 합니다: $baseUrl');
    }
    // 끝의 `/`를 지워 경로를 이어 붙일 때 `//`가 생기지 않게 한다.
    while (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }
    return AppConfig(
      environment: environment,
      apiBaseUrl: baseUrl,
      appVersion: appVersion,
      dataGsmClientId: dataGsmClientId.trim(),
      dataGsmRedirectUri: dataGsmRedirectUri.trim(),
    );
  }

  final AppEnvironment environment;

  /// 서버 주소. 끝에 `/`가 없다. 예: `https://api.example.com`
  final String apiBaseUrl;

  /// `X-Client-Version`에 보내는 앱 버전. 예: `1.0.0`
  final String appVersion;

  final String dataGsmClientId;
  final String dataGsmRedirectUri;

  bool get isDev => environment == AppEnvironment.dev;

  /// [context] 위의 [AppConfigScope]에서 설정을 꺼낸다.
  static AppConfig of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppConfigScope>();
    assert(scope != null, 'AppConfigScope가 위젯 트리에 없습니다.');
    return scope!.config;
  }

  @override
  bool operator ==(Object other) =>
      other is AppConfig &&
      other.environment == environment &&
      other.apiBaseUrl == apiBaseUrl &&
      other.appVersion == appVersion &&
      other.dataGsmClientId == dataGsmClientId &&
      other.dataGsmRedirectUri == dataGsmRedirectUri;

  @override
  int get hashCode => Object.hash(environment, apiBaseUrl, appVersion, dataGsmClientId, dataGsmRedirectUri);
}

/// 하위 위젯에 [AppConfig]를 내려 준다. [AppConfig.of]로 꺼낸다.
class AppConfigScope extends InheritedWidget {
  const AppConfigScope({super.key, required this.config, required super.child});

  final AppConfig config;

  @override
  bool updateShouldNotify(AppConfigScope oldWidget) => config != oldWidget.config;
}
