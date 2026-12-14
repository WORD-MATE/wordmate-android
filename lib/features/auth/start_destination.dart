import '../../api/api_client.dart';
import '../../api/api_exception.dart';
import '../../api/auth_session.dart';
import '../../api/json_reader.dart';
import 'me.dart';

/// 앱을 열었을 때(또는 로그인한 뒤) 처음 보여 줄 화면.
enum StartDestination {
  login,

  /// 필수 약관 동의 전.
  terms,

  /// 담당 반을 고르지 않은 교사.
  teacherClassSelect,
  teacherMain,
  studentMain,
}

/// 저장된 토큰으로 처음 화면을 정한다.
///
/// 서버의 다음 단계 판단(약관 동의 → 교사 담당 반 선택 → 홈)과 같은 순서다.
/// 토큰이 없으면 서버에 묻지 않고 [StartDestination.login].
/// 서버에 닿지 못하면 `ApiException`을 그대로 던진다. 토큰이 무효면 `ApiClient`가 로그아웃시키고
/// 여기서는 [StartDestination.login]을 돌려준다.
Future<StartDestination> resolveStartDestination(AuthSession session, ApiClient api) async {
  if (!session.isSignedIn && !await session.restore()) return StartDestination.login;

  try {
    final [me, agreements] = await Future.wait([api.get('/users/me'), api.get('/users/me/agreements')]);
    final needsAgreement = JsonReader.boolean(JsonReader.map(agreements, 'AgreementStatus'), 'needsAgreement');
    return destinationFor(Me.fromJson(me), needsAgreement: needsAgreement);
  } on ApiException {
    if (!session.isSignedIn) return StartDestination.login;
    rethrow;
  }
}

/// 사용자 정보로 처음 화면을 정한다.
StartDestination destinationFor(Me me, {required bool needsAgreement}) {
  if (needsAgreement) return StartDestination.terms;
  if (!me.isTeacher) return StartDestination.studentMain;
  // 관리자 겸 교사는 반을 고르지 않아도 된다.
  if (me.teacherClassIds.isEmpty && !me.isAdmin) return StartDestination.teacherClassSelect;
  return StartDestination.teacherMain;
}
