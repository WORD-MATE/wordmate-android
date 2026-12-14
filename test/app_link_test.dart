import 'package:flutter_test/flutter_test.dart';
import 'package:wordmate/app/app_link.dart';

AppLink? _parse(String link) => AppLink.parse(Uri.parse(link));

void main() {
  test('단어팩 공유 링크를 읽는다 (대소문자 유지)', () {
    expect(_parse('wordmate://packs/shared/AbCdEf234567'), const SharedPackLink('AbCdEf234567'));
  });

  test('대결방 초대 링크를 읽고 코드를 대문자로 맞춘다', () {
    expect(_parse('wordmate://battle/rooms/AB12CD'), const BattleInviteLink('AB12CD'));
    expect(_parse('wordmate://battle/rooms/ab12cd'), const BattleInviteLink('AB12CD'));
  });

  test('끝의 / 와 쿼리는 무시한다', () {
    expect(_parse('wordmate://packs/shared/AbCdEf234567/'), const SharedPackLink('AbCdEf234567'));
    expect(_parse('wordmate://battle/rooms/AB12CD?from=kakao'), const BattleInviteLink('AB12CD'));
  });

  test('웹 도메인 링크도 같은 경로로 읽는다', () {
    expect(_parse('https://wordmate.example.com/packs/shared/AbCdEf234567'), const SharedPackLink('AbCdEf234567'));
    expect(_parse('https://wordmate.example.com/battle/rooms/AB12CD'), const BattleInviteLink('AB12CD'));
  });

  test('모르는 링크는 null', () {
    for (final link in [
      'wordmate://callback?code=x',
      'wordmate://packs/AbCdEf234567',
      'wordmate://packs/shared/',
      'wordmate://packs/shared/abc', // 너무 짧음
      'wordmate://packs/shared/AbCd-ef', // 허용하지 않는 글자
      'wordmate://battle/rooms/AB12CD/extra',
      'http://wordmate.example.com/packs/shared/AbCdEf234567',
      'other://packs/shared/AbCdEf234567',
    ]) {
      expect(_parse(link), isNull, reason: link);
    }
  });
}
