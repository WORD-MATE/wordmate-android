import 'api_exception.dart';
import 'api_time.dart';

/// 서버 JSON 응답에서 값을 꺼낸다. 형식이 다르면 [ResponseFormatException].
///
/// ```dart
/// final map = JsonReader.map(json, 'WordPack');
/// final name = JsonReader.string(map, 'name');
/// final updatedAt = JsonReader.instant(map, 'updatedAt');
/// ```
abstract final class JsonReader {
  static Map<String, Object?> map(Object? json, String what) {
    if (json is Map<String, Object?>) return json;
    throw ResponseFormatException('$what: 객체가 아님 (${json.runtimeType})');
  }

  static T _read<T>(Map<String, Object?> map, String key) {
    final value = map[key];
    if (value is T) return value;
    throw ResponseFormatException('$key: $T가 아님 (${value.runtimeType})');
  }

  static String string(Map<String, Object?> map, String key) => _read<String>(map, key);
  static String? stringOrNull(Map<String, Object?> map, String key) => _read<String?>(map, key);

  static bool boolean(Map<String, Object?> map, String key) => _read<bool>(map, key);
  static bool? booleanOrNull(Map<String, Object?> map, String key) => _read<bool?>(map, key);

  /// JSON 숫자는 `1.0`처럼 올 수도 있어 소수점 아래가 0이면 정수로 받는다.
  static int integer(Map<String, Object?> map, String key) =>
      integerOrNull(map, key) ?? (throw ResponseFormatException('$key: int가 아님 (Null)'));

  static int? integerOrNull(Map<String, Object?> map, String key) {
    final value = _read<num?>(map, key);
    if (value == null || value is int) return value as int?;
    if (value == value.truncateToDouble()) return value.toInt();
    throw ResponseFormatException('$key: int가 아님 ($value)');
  }

  static double number(Map<String, Object?> map, String key) => _read<num>(map, key).toDouble();
  static double? numberOrNull(Map<String, Object?> map, String key) => _read<num?>(map, key)?.toDouble();

  static List<Object?> list(Map<String, Object?> map, String key) => _read<List<Object?>>(map, key);

  /// ISO-8601 UTC 시각.
  static DateTime instant(Map<String, Object?> map, String key) => ApiTime.parseInstant(string(map, key), key);
  static DateTime? instantOrNull(Map<String, Object?> map, String key) {
    final value = stringOrNull(map, key);
    return value == null ? null : ApiTime.parseInstant(value, key);
  }

  /// KST 날짜 `YYYY-MM-DD`.
  static KstDate date(Map<String, Object?> map, String key) => KstDate.parse(string(map, key), key);
  static KstDate? dateOrNull(Map<String, Object?> map, String key) {
    final value = stringOrNull(map, key);
    return value == null ? null : KstDate.parse(value, key);
  }

  /// 서버 enum 문자열을 Dart enum으로. 모르는 값이면 [fallback], 없으면 [ResponseFormatException].
  ///
  /// 서버에 값이 새로 생겨도 앱이 죽지 않도록 가능하면 [fallback]을 준다.
  static E enumValue<E extends Enum>(Map<String, Object?> map, String key, List<E> values, {E? fallback}) {
    final raw = string(map, key);
    for (final value in values) {
      if (_serverName(value) == raw) return value;
    }
    if (fallback != null) return fallback;
    throw ResponseFormatException('$key: 모르는 값 $raw');
  }

  /// `teacherClassSelect` → `TEACHER_CLASS_SELECT`
  static String _serverName(Enum value) =>
      value.name.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]}').toUpperCase();
}
