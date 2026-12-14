import '../../api/api_client.dart';
import '../../api/json_reader.dart';

/// 약관 하나. [id]는 서버의 약관 종류(`TERMS`·`PRIVACY`·`MARKETING`).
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

/// 고객센터에서 볼 수 있는 약관. 서버에 목록 API가 없어 종류가 정해져 있다.
const appPolicies = [
  PolicySummary(id: 'TERMS', title: '서비스 이용약관', required: true),
  PolicySummary(id: 'PRIVACY', title: '개인정보 처리방침', required: true),
  PolicySummary(id: 'MARKETING', title: '마케팅 정보 수신 동의', required: false),
];

/// 약관 전문 (`GET /policies/{type}`). 시행 중인 버전.
Future<PolicyDocument> fetchPolicy(ApiClient api, String type) => api
    .send('GET', '/policies/${Uri.encodeComponent(type)}', authenticated: false)
    .then(PolicyDocument.fromJson);

/// 약관 전문.
class PolicyDocument {
  const PolicyDocument({required this.title, required this.content});

  factory PolicyDocument.fromJson(Object? json) {
    final map = JsonReader.map(json, 'PolicyDetail');
    return PolicyDocument(title: JsonReader.string(map, 'title'), content: JsonReader.string(map, 'content'));
  }

  /// 예: `마케팅 정보 수신 동의`.
  final String title;

  /// 마크다운. `## 소제목` 아래 본문으로 나눠 그린다.
  final String content;
}
