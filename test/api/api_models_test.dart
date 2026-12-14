import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/api/api_exception.dart';
import 'package:wordmate/api/api_page.dart';
import 'package:wordmate/api/api_time.dart';
import 'package:wordmate/api/json_reader.dart';

enum _NextStep { termsAgreement, teacherClassSelect, home, unknown }

void main() {
  group('ServerException.fromResponse', () {
    test('서버 오류 본문을 읽는다', () {
      final e = ServerException.fromResponse(
        403,
        '{"code":"ACCOUNT_SUSPENDED","message":"이용이 정지된 계정입니다.",'
            '"detail":{"reason":"욕설","until":"2026-12-20T00:00:00.000Z"},"traceId":"req-1"}',
      );
      expect(e.statusCode, 403);
      expect(e.code, ApiErrorCode.accountSuspended);
      expect(e.message, '이용이 정지된 계정입니다.');
      expect(e.detailString('until'), '2026-12-20T00:00:00.000Z');
      expect(e.detailString('missing'), isNull);
      expect(e.traceId, 'req-1');
    });

    test('본문이 비었거나 JSON이 아니면 상태 코드로 기본 오류를 만든다', () {
      final empty = ServerException.fromResponse(502, '');
      expect(empty.code, ApiErrorCode.internalError);
      expect(empty.message, isNotEmpty);

      final html = ServerException.fromResponse(429, '<html>Too Many</html>');
      expect(html.code, ApiErrorCode.rateLimited);

      final update = ServerException.fromResponse(426, '[]');
      expect(update.code, ApiErrorCode.updateRequired);
    });

    test('code·message가 비었으면 기본값으로 채운다', () {
      final e = ServerException.fromResponse(404, '{"code":"","message":null,"detail":null}');
      expect(e.code, ApiErrorCode.notFound);
      expect(e.message, '리소스를 찾을 수 없습니다.');
      expect(e.detail, isNull);
    });
  });

  test('NetworkException은 시간 초과와 연결 끊김을 다른 문구로 보여 준다', () {
    expect(const NetworkException().message, isNot(const NetworkException(timedOut: true).message));
  });

  group('CursorPage·Page', () {
    test('items와 nextCursor를 읽는다', () {
      final page = CursorPage.fromJson(
        {'items': [1, 2], 'nextCursor': 'abc'},
        (item) => item as int,
      );
      expect(page.items, [1, 2]);
      expect(page.nextCursor, 'abc');
      expect(page.hasMore, isTrue);
    });

    test('nextCursor가 null이면 마지막 페이지', () {
      final page = CursorPage.fromJson({'items': [], 'nextCursor': null}, (item) => item);
      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });

    test('Page는 totalCount를 읽는다', () {
      final page = Page.fromJson({'items': ['a'], 'totalCount': 31}, (item) => item as String);
      expect(page.items, ['a']);
      expect(page.totalCount, 31);
    });

    test('형식이 다르면 ResponseFormatException', () {
      expect(() => CursorPage.fromJson([], (item) => item), throwsA(isA<ResponseFormatException>()));
      expect(() => CursorPage.fromJson({'items': 'x'}, (item) => item), throwsA(isA<ResponseFormatException>()));
    });
  });

  group('JsonReader', () {
    final map = <String, Object?>{
      'name': '토익',
      'count': 3,
      'countDouble': 3.0,
      'ratio': 0.5,
      'done': true,
      'at': '2026-12-14T01:43:23.000Z',
      'date': '2026-12-14',
      'step': 'TEACHER_CLASS_SELECT',
      'nothing': null,
    };

    test('값을 타입에 맞게 꺼낸다', () {
      expect(JsonReader.string(map, 'name'), '토익');
      expect(JsonReader.integer(map, 'count'), 3);
      expect(JsonReader.integer(map, 'countDouble'), 3);
      expect(JsonReader.number(map, 'ratio'), 0.5);
      expect(JsonReader.boolean(map, 'done'), isTrue);
      expect(JsonReader.instant(map, 'at'), DateTime.utc(2026, 12, 14, 1, 43, 23));
      expect(JsonReader.date(map, 'date'), KstDate(2026, 12, 14));
      expect(JsonReader.stringOrNull(map, 'nothing'), isNull);
      expect(JsonReader.stringOrNull(map, 'absent'), isNull);
      expect(JsonReader.instantOrNull(map, 'nothing'), isNull);
    });

    test('타입이 다르면 ResponseFormatException', () {
      expect(() => JsonReader.string(map, 'count'), throwsA(isA<ResponseFormatException>()));
      expect(() => JsonReader.integer(map, 'ratio'), throwsA(isA<ResponseFormatException>()));
      expect(() => JsonReader.integer(map, 'absent'), throwsA(isA<ResponseFormatException>()));
      expect(() => JsonReader.map('x', 'Thing'), throwsA(isA<ResponseFormatException>()));
    });

    test('enum은 서버 이름(UPPER_SNAKE)으로 찾고, 모르는 값은 fallback', () {
      expect(JsonReader.enumValue(map, 'step', _NextStep.values), _NextStep.teacherClassSelect);
      expect(
        JsonReader.enumValue({'step': 'NEW_STEP'}, 'step', _NextStep.values, fallback: _NextStep.unknown),
        _NextStep.unknown,
      );
      expect(
        () => JsonReader.enumValue({'step': 'NEW_STEP'}, 'step', _NextStep.values),
        throwsA(isA<ResponseFormatException>()),
      );
    });
  });

  group('ApiTime·KstDate', () {
    test('시간대가 있는 시각만 받고 UTC로 바꾼다', () {
      expect(ApiTime.parseInstant('2026-12-14T10:00:00+09:00'), DateTime.utc(2026, 12, 14, 1));
      expect(ApiTime.parseInstant('2026-12-14T01:00:00Z').isUtc, isTrue);
      expect(() => ApiTime.parseInstant('2026-12-14T01:00:00'), throwsA(isA<ResponseFormatException>()));
      expect(() => ApiTime.parseInstant('어제Z'), throwsA(isA<ResponseFormatException>()));
    });

    test('UTC 15시부터는 KST로 다음 날이다', () {
      expect(KstDate.fromInstant(DateTime.utc(2026, 12, 14, 14, 59)), KstDate(2026, 12, 14));
      expect(KstDate.fromInstant(DateTime.utc(2026, 12, 14, 15)), KstDate(2026, 12, 15));
      expect(KstDate.today(now: DateTime.utc(2026, 12, 31, 15)), KstDate(2027, 1, 1));
    });

    test('YYYY-MM-DD만 받고, 없는 날짜는 실패한다', () {
      expect(KstDate.parse('2026-01-05').toString(), '2026-01-05');
      for (final value in ['2026-1-5', '2026-02-30', '2026/01/05', '']) {
        expect(() => KstDate.parse(value), throwsA(isA<ResponseFormatException>()), reason: value);
      }
    });

    test('날짜 계산과 비교', () {
      final d = KstDate(2026, 12, 31);
      expect(d.addDays(1), KstDate(2027, 1, 1));
      expect(d.addDays(-31), KstDate(2026, 11, 30));
      expect(KstDate(2027, 1, 1).differenceInDays(d), 1);
      expect(d.isBefore(KstDate(2027, 1, 1)), isTrue);
      expect(d.isAfter(KstDate(2027, 1, 1)), isFalse);
      expect(KstDate(2026, 12, 14).weekday, DateTime.monday);
    });
  });
}
