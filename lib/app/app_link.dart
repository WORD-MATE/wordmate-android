import 'package:flutter/foundation.dart';

/// 앱이 받는 `wordmate://` 공유 링크.
///
/// 서버(`SHARE_LINK_BASE`)가 만드는 모양:
/// - 단어팩 공유: `wordmate://packs/shared/{공유 코드}` → [SharedPackLink]
/// - 대결방 초대: `wordmate://battle/rooms/{초대 코드}` → [BattleInviteLink]
///
/// 서버에 웹 도메인이 생기면 `https://도메인/packs/shared/{코드}`처럼 같은 경로가 도메인 뒤에 붙는다.
/// [AppLink.parse]는 두 모양을 모두 읽는다.
///
/// 로그인 콜백(`wordmate://callback`)은 여기서 다루지 않는다. 로그인 라이브러리가 따로 받는다.
@immutable
sealed class AppLink {
  const AppLink();

  /// 앱 스킴. AndroidManifest의 intent-filter와 같아야 한다.
  static const scheme = 'wordmate';

  /// [uri]를 앱 안의 대상으로 바꾼다. 모르는 링크면 null.
  static AppLink? parse(Uri uri) {
    final List<String> segments;
    if (uri.isScheme(scheme)) {
      // wordmate://packs/shared/x 에서 `packs`는 host, 나머지는 path.
      segments = [uri.host, ...uri.pathSegments].where((s) => s.isNotEmpty).toList();
    } else if (uri.isScheme('https')) {
      segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    } else {
      return null;
    }
    return switch (segments) {
      ['packs', 'shared', final code] when _shareCode.hasMatch(code) => SharedPackLink(code),
      ['battle', 'rooms', final code] when _inviteCode.hasMatch(code) => BattleInviteLink(code.toUpperCase()),
      _ => null,
    };
  }

  /// 단어팩 공유 코드: 헷갈리는 글자를 뺀 영문 대소문자·숫자 (서버는 12자). 대소문자를 구분한다.
  static final _shareCode = RegExp(r'^[A-Za-z0-9]{4,32}$');

  /// 대결방 초대 코드: 영문 대문자·숫자 (서버는 6자).
  static final _inviteCode = RegExp(r'^[A-Za-z0-9]{4,16}$');
}

/// 공유받은 단어팩 열기.
final class SharedPackLink extends AppLink {
  const SharedPackLink(this.shareCode);

  final String shareCode;

  @override
  bool operator ==(Object other) => other is SharedPackLink && other.shareCode == shareCode;

  @override
  int get hashCode => shareCode.hashCode;

  @override
  String toString() => 'SharedPackLink($shareCode)';
}

/// 초대받은 대결방 참가.
final class BattleInviteLink extends AppLink {
  const BattleInviteLink(this.inviteCode);

  /// 대문자로 맞춘 초대 코드.
  final String inviteCode;

  @override
  bool operator ==(Object other) => other is BattleInviteLink && other.inviteCode == inviteCode;

  @override
  int get hashCode => inviteCode.hashCode;

  @override
  String toString() => 'BattleInviteLink($inviteCode)';
}
