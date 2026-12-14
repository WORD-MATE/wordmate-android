/// 동의할 약관 하나 (`GET /policies`).
class PolicySummary {
  const PolicySummary({required this.id, required this.title, required this.required});

  final String id;

  /// 예: `서비스 이용약관`.
  final String title;

  /// 필수 약관이면 동의해야 시작할 수 있다.
  final bool required;

  /// 화면에 보이는 이름. 예: `[필수] 서비스 이용약관`.
  String get label => '[${required ? '필수' : '선택'}] $title';
}

/// 약관 동의 화면 데이터.
class TermsAgreementData {
  const TermsAgreementData({required this.userName, required this.policies});

  /// 인사말에 쓰는 이름. 예: `한국`.
  final String userName;

  final List<PolicySummary> policies;
}

/// 약관 전문.
class PolicyDocument {
  const PolicyDocument({required this.title, required this.content});

  /// 예: `마케팅 정보 수신 동의`.
  final String title;

  /// 마크다운. `## 소제목` 아래 본문으로 나눠 그린다.
  final String content;
}
