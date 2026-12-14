import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// 서버가 발급한 토큰 한 쌍.
@immutable
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  /// `Authorization: Bearer`에 쓰는 토큰. 30분.
  final String accessToken;

  /// `POST /auth/refresh`·`POST /auth/logout`에 쓰는 토큰. 30일, 쓸 때마다 새로 바뀐다.
  final String refreshToken;

  @override
  bool operator ==(Object other) =>
      other is AuthTokens && other.accessToken == accessToken && other.refreshToken == refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  /// 토큰 값은 로그에 남기지 않는다.
  @override
  String toString() => 'AuthTokens(…)';
}

/// 토큰을 기기에 보관한다.
abstract interface class TokenStore {
  Future<AuthTokens?> read();
  Future<void> write(AuthTokens tokens);
  Future<void> clear();
}

/// Android Keystore로 암호화해 보관한다 (`flutter_secure_storage`).
class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _key = 'auth_tokens';

  @override
  Future<AuthTokens?> read() async {
    final String? raw;
    try {
      raw = await _storage.read(key: _key);
    } on Exception {
      // 키가 망가졌으면(앱 재설치·백업 복원 등) 다시 로그인하게 한다.
      await clear();
      return null;
    }
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return AuthTokens(accessToken: json['accessToken']! as String, refreshToken: json['refreshToken']! as String);
    } on Object {
      await clear();
      return null;
    }
  }

  @override
  Future<void> write(AuthTokens tokens) => _storage.write(
        key: _key,
        value: jsonEncode({'accessToken': tokens.accessToken, 'refreshToken': tokens.refreshToken}),
      );

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// 메모리에만 두는 저장소. 테스트용.
class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.tokens]);

  AuthTokens? tokens;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> write(AuthTokens tokens) async => this.tokens = tokens;

  @override
  Future<void> clear() async => tokens = null;
}

/// 로그아웃된 이유.
enum SignOutReason {
  /// 사용자가 로그아웃함.
  userRequested,

  /// 리프레시 토큰 만료(30일)·원격 로그아웃 등으로 다시 로그인해야 함.
  sessionExpired,

  /// 이미 쓴 리프레시 토큰이 다시 쓰여 서버가 이 기기를 로그아웃함.
  refreshReused,
}

/// 로그인 상태와 토큰.
///
/// 앱 시작 때 [restore]로 저장된 토큰을 읽고, 로그인하면 [signIn], 로그아웃하면 [signOut].
/// 토큰 갱신은 `ApiClient`가 한다. 갱신에 실패해 로그아웃되면 [signedOut]으로 알려 준다.
class AuthSession extends ChangeNotifier {
  AuthSession(this._store);

  final TokenStore _store;
  AuthTokens? _tokens;
  final _signedOut = StreamController<SignOutReason>.broadcast();

  AuthTokens? get tokens => _tokens;
  bool get isSignedIn => _tokens != null;

  /// 로그아웃될 때마다 이유를 보낸다. 앱은 이걸 듣고 로그인 화면으로 보낸다.
  Stream<SignOutReason> get signedOut => _signedOut.stream;

  /// 저장된 토큰을 읽는다. 로그인돼 있으면 true.
  Future<bool> restore() async {
    _tokens = await _store.read();
    notifyListeners();
    return isSignedIn;
  }

  /// 로그인·토큰 갱신 결과를 저장한다.
  Future<void> signIn(AuthTokens tokens) async {
    _tokens = tokens;
    notifyListeners();
    await _store.write(tokens);
  }

  /// 토큰을 지우고 [signedOut]으로 알린다. 이미 로그아웃 상태면 아무것도 하지 않는다.
  Future<void> signOut(SignOutReason reason) async {
    if (_tokens == null) return;
    _tokens = null;
    notifyListeners();
    await _store.clear();
    _signedOut.add(reason);
  }

  @override
  void dispose() {
    _signedOut.close();
    super.dispose();
  }
}
