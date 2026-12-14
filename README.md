# wordmate-android

WORD MATE 학생·교사용 앱 (Flutter). 서버는 [wordmate-backend](https://github.com/WORD-MATE/wordmate-backend)입니다.

## 실행

```bash
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

| 설정 파일 | 서버 |
| --- | --- |
| `config/dev.json` | 개발 서버 `https://wordmate-dev.https.gsmsv.site` |
| `config/local.json` | PC에서 띄운 로컬 서버. 에뮬레이터에서 `http://10.0.2.2:3000`(PC의 `localhost:3000`) |
| `config/prod.example.json` | 상용 서버 `https://wordmate-api.https.gsmsv.site` (아래 "빌드 설정" 참고) |

- API 문서(스웨거): https://wordmate-dev.https.gsmsv.site/swagger-ui/index.html
- 모니터링: https://wordmate-monitor.https.gsmsv.site/

## 빌드 설정

`--dart-define-from-file`(또는 `--dart-define=키=값`)으로 넣습니다. 코드에서는 `AppConfig.of(context)`로 읽습니다.

| 키                     | 설명                                                                           |
| ---------------------- | ------------------------------------------------------------------------------ |
| `APP_ENV`              | `dev`(기본) / `prod`                                                           |
| `API_BASE_URL`         | 서버 주소. dev에서 비우면 개발 서버, prod에서는 https 주소가 필수         |
| `DATAGSM_CLIENT_ID`    | DataGSM OAuth 클라이언트 ID                                                    |
| `DATAGSM_REDIRECT_URI` | DataGSM 로그인 뒤 돌아올 주소. 서버의 `DATAGSM_REDIRECT_URIS`에 있어야 함      |

상용 빌드는 `config/prod.example.json`을 `config/prod.json`으로 복사해 값을 채우고 빌드합니다. `config/prod.json`은 git에 올리지 않습니다.

```bash
flutter build appbundle --dart-define-from-file=config/prod.json
```

앱 버전(`X-Client-Version`)은 `pubspec.yaml`의 `version`을 씁니다.

## 검사

```bash
flutter analyze
flutter test
```

PR과 `main` push에서 GitHub Actions(`.github/workflows/ci.yml`)가 같은 검사를 돌립니다.
