import 'dart:convert';

/// 서버 API 호출이 실패한 이유.
///
/// - [ServerException]: 서버가 오류 응답(`{ code, message, detail, traceId }`)을 돌려줌
/// - [NetworkException]: 서버에 닿지 못함 (연결 끊김·시간 초과)
/// - [ResponseFormatException]: 성공 응답인데 형식이 예상과 다름
///
/// [message]는 사용자에게 그대로 보여 줄 수 있는 문구다.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;
}

/// 서버가 돌려준 오류 응답.
final class ServerException extends ApiException {
  const ServerException({
    required this.statusCode,
    required this.code,
    required String message,
    this.detail,
    this.traceId,
  }) : super(message);

  /// 오류 응답 본문을 읽는다. 본문이 비었거나 형식이 다르면 [statusCode]로 기본 오류를 만든다.
  factory ServerException.fromResponse(int statusCode, String body) {
    Object? json;
    try {
      json = body.isEmpty ? null : jsonDecode(body);
    } on FormatException {
      json = null;
    }
    final fallback = _fallback(statusCode);
    if (json is! Map<String, Object?>) {
      return ServerException(statusCode: statusCode, code: fallback.code, message: fallback.message);
    }
    final code = json['code'];
    final message = json['message'];
    final detail = json['detail'];
    final traceId = json['traceId'];
    return ServerException(
      statusCode: statusCode,
      code: code is String && code.isNotEmpty ? code : fallback.code,
      message: message is String && message.isNotEmpty ? message : fallback.message,
      detail: detail is Map<String, Object?> ? detail : null,
      traceId: traceId is String ? traceId : null,
    );
  }

  final int statusCode;

  /// 서버 오류 코드. 앱 전체에서 다루는 코드는 [ApiErrorCode]에 있다.
  final String code;

  /// 코드별 추가 정보. 예: `ACCOUNT_SUSPENDED`면 `{ reason, until }`.
  final Map<String, Object?>? detail;

  /// 서버 로그를 찾을 때 쓰는 요청 ID.
  final String? traceId;

  /// detail에 담긴 문자열 값을 꺼낸다. 예: `detailString('until')`
  String? detailString(String key) {
    final value = detail?[key];
    return value is String ? value : null;
  }

  static ({String code, String message}) _fallback(int status) => switch (status) {
        400 => (code: ApiErrorCode.invalidRequest, message: '잘못된 요청입니다.'),
        401 => (code: ApiErrorCode.authInvalid, message: '인증이 필요합니다.'),
        403 => (code: ApiErrorCode.forbidden, message: '권한이 없습니다.'),
        404 => (code: ApiErrorCode.notFound, message: '리소스를 찾을 수 없습니다.'),
        409 => (code: ApiErrorCode.conflict, message: '현재 상태와 충돌합니다.'),
        426 => (code: ApiErrorCode.updateRequired, message: '앱 업데이트가 필요합니다.'),
        429 => (code: ApiErrorCode.rateLimited, message: '요청이 너무 많아요. 잠시 후 다시 시도해 주세요.'),
        503 => (code: ApiErrorCode.serviceUnavailable, message: '서비스를 일시적으로 사용할 수 없습니다.'),
        >= 500 => (code: ApiErrorCode.internalError, message: '서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.'),
        _ => (code: ApiErrorCode.invalidRequest, message: '잘못된 요청입니다.'),
      };

  @override
  String toString() => 'ServerException($statusCode $code: $message, traceId=$traceId)';
}

/// 서버에 닿지 못했다.
final class NetworkException extends ApiException {
  const NetworkException({this.timedOut = false, this.cause})
      : super(timedOut ? '응답이 늦어지고 있어요. 잠시 후 다시 시도해 주세요.' : '인터넷 연결을 확인해 주세요.');

  final bool timedOut;
  final Object? cause;

  @override
  String toString() => 'NetworkException(timedOut=$timedOut, cause=$cause)';
}

/// 성공 응답의 형식이 예상과 달랐다. 앱과 서버 버전이 맞지 않을 때 생긴다.
final class ResponseFormatException extends ApiException {
  const ResponseFormatException(this.reason) : super('응답을 읽지 못했어요. 잠시 후 다시 시도해 주세요.');

  final String reason;

  @override
  String toString() => 'ResponseFormatException($reason)';
}

/// 앱 전체에서 다루는 서버 오류 코드. 기능별 코드(`ROOM_FULL` 등)는 각 기능에서 다룬다.
abstract final class ApiErrorCode {
  // 공통
  static const invalidRequest = 'INVALID_REQUEST';
  static const forbidden = 'FORBIDDEN';
  static const notFound = 'NOT_FOUND';
  static const conflict = 'CONFLICT';
  static const rateLimited = 'RATE_LIMITED';
  static const internalError = 'INTERNAL_ERROR';
  static const serviceUnavailable = 'SERVICE_UNAVAILABLE';

  /// 같은 `Idempotency-Key` 요청이 아직 처리 중.
  static const idempotencyInProgress = 'IDEMPOTENCY_IN_PROGRESS';

  // 앱 상태
  /// 426. 최소 버전보다 낮음 → 업데이트 안내.
  static const updateRequired = 'UPDATE_REQUIRED';

  /// 503. 점검 중 → 점검 안내.
  static const maintenance = 'MAINTENANCE';

  // 인증 (401)
  /// 액세스 토큰 만료 → `POST /auth/refresh` 후 한 번 다시 시도.
  static const authTokenExpired = 'AUTH_TOKEN_EXPIRED';
  static const authInvalid = 'AUTH_INVALID';
  static const authRefreshExpired = 'AUTH_REFRESH_EXPIRED';

  /// 리프레시 토큰 재사용 감지 → 강제 로그아웃.
  static const authRefreshReused = 'AUTH_REFRESH_REUSED';

  // 계정 (403)
  /// detail `{ reason, until }`.
  static const accountSuspended = 'ACCOUNT_SUSPENDED';

  /// detail `{ reason: GRADUATED_OR_LEFT | DATAGSM_PENDING }`.
  static const accountInactive = 'ACCOUNT_INACTIVE';

  /// detail `{ until }`.
  static const authWithdrawnSuspended = 'AUTH_WITHDRAWN_SUSPENDED';
  static const authDataGsmFailed = 'AUTH_DATAGSM_FAILED';
  /// 필수 약관 미동의 → 약관 동의 화면.
  static const termsAgreementRequired = 'TERMS_AGREEMENT_REQUIRED';

  /// 교사가 담당 반을 고르지 않음 → 반 선택 화면.
  static const teacherClassRequired = 'TEACHER_CLASS_REQUIRED';
}
