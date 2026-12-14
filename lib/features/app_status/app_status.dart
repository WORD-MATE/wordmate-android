import '../../api/api_client.dart';
import '../../api/api_exception.dart';
import '../../api/json_reader.dart';

/// 앱 업데이트 필요 정도.
enum UpdateStatus { none, recommended, required }

/// `GET /app/status` — 점검·업데이트 상태.
class AppStatus {
  const AppStatus({required this.block, required this.updateStatus, this.storeUrl});

  factory AppStatus.fromJson(Object? json) {
    final map = JsonReader.map(json, 'AppStatus');
    final maintenance = JsonReader.map(map['maintenance'], 'maintenance');
    final update = JsonReader.map(map['update'], 'update');
    final updateStatus = JsonReader.enumValue(update, 'status', UpdateStatus.values, fallback: UpdateStatus.none);
    final storeUrl = JsonReader.stringOrNull(update, 'storeUrl');
    return AppStatus(
      block: JsonReader.boolean(maintenance, 'active')
          ? MaintenanceBlock(
              message: JsonReader.stringOrNull(maintenance, 'message'),
              endsAt: JsonReader.instantOrNull(maintenance, 'endsAt'),
            )
          : updateStatus == UpdateStatus.required
              ? UpdateRequiredBlock(storeUrl: storeUrl)
              : null,
      updateStatus: updateStatus,
      storeUrl: storeUrl,
    );
  }

  /// 앱을 쓸 수 없게 막는 상태. 없으면 null.
  final AppBlock? block;
  final UpdateStatus updateStatus;

  /// 스토어 주소. 서버에 없으면 null.
  final String? storeUrl;
}

/// 시작할 때 서버 상태를 묻는다. 로그인 전에도, 점검 중에도 답한다.
Future<AppStatus> fetchAppStatus(ApiClient api) => api
    .send(
      'GET',
      '/app/status',
      query: {'platform': ApiClient.platform, 'version': api.config.appVersion},
      authenticated: false,
    )
    .then(AppStatus.fromJson);

/// 앱을 쓸 수 없게 막는 서버 상태.
sealed class AppBlock {
  const AppBlock();

  /// 아무 요청이 받은 점검·강제 업데이트 오류. 다른 오류면 null.
  static AppBlock? fromServerError(ServerException error) => switch (error.code) {
        ApiErrorCode.maintenance => MaintenanceBlock(
            message: error.detailString('message'),
            endsAt: switch (error.detailString('endsAt')) {
              final String raw => DateTime.tryParse(raw)?.toUtc(),
              null => null,
            },
          ),
        ApiErrorCode.updateRequired => UpdateRequiredBlock(storeUrl: error.detailString('storeUrl')),
        _ => null,
      };
}

/// 서버 점검 중.
final class MaintenanceBlock extends AppBlock {
  const MaintenanceBlock({this.message, this.endsAt});

  /// 운영자가 쓴 안내. 없을 수 있다.
  final String? message;

  /// 끝날 예정 시각(UTC). 없을 수 있다.
  final DateTime? endsAt;
}

/// 최소 버전보다 낮아 업데이트해야 함.
final class UpdateRequiredBlock extends AppBlock {
  const UpdateRequiredBlock({this.storeUrl});

  final String? storeUrl;
}
