import 'package:flutter/foundation.dart';

import 'api_exception.dart';

/// 서버 시각(ISO-8601 UTC) 다루기.
abstract final class ApiTime {
  /// 한국 표준시. 서버의 날짜(`YYYY-MM-DD`)·하루 경계는 모두 KST 기준이다.
  static const kstOffset = Duration(hours: 9);

  /// `2026-12-14T01:43:23.000Z` → UTC [DateTime]. 시간대가 없거나 틀리면 [ResponseFormatException].
  static DateTime parseInstant(String value, [String field = 'time']) {
    // 시간대 표시(Z 또는 ±hh:mm)가 없는 값은 기기 시간대로 읽혀 틀어지므로 받지 않는다.
    if (!RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(value)) {
      throw ResponseFormatException('$field: 시간대가 없는 시각 $value');
    }
    final parsed = DateTime.tryParse(value);
    if (parsed == null) throw ResponseFormatException('$field: 시각 형식이 아님 $value');
    return parsed.toUtc();
  }

  /// 요청에 보내는 시각 문자열.
  static String formatInstant(DateTime time) => time.toUtc().toIso8601String();
}

/// 서버의 KST 날짜 `YYYY-MM-DD`. 시각 없이 날짜만 다룬다.
@immutable
class KstDate implements Comparable<KstDate> {
  KstDate(this.year, this.month, this.day) {
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw ArgumentError('없는 날짜: $year-$month-$day');
    }
  }

  /// [instant]가 KST로 며칠인지.
  factory KstDate.fromInstant(DateTime instant) {
    final kst = instant.toUtc().add(ApiTime.kstOffset);
    return KstDate(kst.year, kst.month, kst.day);
  }

  /// 지금 KST 날짜. [now]는 테스트용.
  factory KstDate.today({DateTime? now}) => KstDate.fromInstant(now ?? DateTime.now());

  /// `2026-12-14` 형식만 받는다. 틀리면 [ResponseFormatException].
  factory KstDate.parse(String value, [String field = 'date']) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match != null) {
      try {
        return KstDate(int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
      } on ArgumentError {
        // 아래에서 형식 오류로 던진다.
      }
    }
    throw ResponseFormatException('$field: 날짜 형식이 아님 $value');
  }

  final int year;
  final int month;
  final int day;

  /// 요일. 월요일 1 ~ 일요일 7 ([DateTime.monday] 등과 같음).
  int get weekday => DateTime.utc(year, month, day).weekday;

  KstDate addDays(int days) {
    final d = DateTime.utc(year, month, day + days);
    return KstDate(d.year, d.month, d.day);
  }

  /// [other]부터 이 날짜까지 며칠인지. 같으면 0, 이 날짜가 앞이면 음수.
  int differenceInDays(KstDate other) =>
      DateTime.utc(year, month, day).difference(DateTime.utc(other.year, other.month, other.day)).inDays;

  /// 서버에 보내는 `YYYY-MM-DD`.
  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(KstDate other) => differenceInDays(other).sign;

  bool isBefore(KstDate other) => compareTo(other) < 0;
  bool isAfter(KstDate other) => compareTo(other) > 0;

  @override
  bool operator ==(Object other) => other is KstDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}
