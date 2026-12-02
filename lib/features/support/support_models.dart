/// 공지 목록 한 줄 (`GET /notices`).
class NoticeSummary {
  const NoticeSummary({required this.id, required this.title, required this.date, this.pinned = false, this.isNew = false});

  final String id;
  final String title;

  /// 예: `2026.11.02`.
  final String date;
  final bool pinned;
  final bool isNew;
}

/// 공지 본문 (`GET /notices/{id}`).
class NoticeDetail {
  const NoticeDetail({required this.title, required this.date, required this.body, this.pinned = false});

  final String title;
  final String date;
  final String body;
  final bool pinned;
}

/// 자주 묻는 질문.
class FaqEntry {
  const FaqEntry({required this.question, required this.answer});

  final String question;
  final String answer;
}

/// 1:1 문의 유형.
enum InquiryType {
  account('계정'),
  study('학습'),
  battle('대결·랭킹'),
  bug('오류 신고'),
  other('기타');

  const InquiryType(this.label);

  final String label;
}

/// 내 1:1 문의 한 건.
class Inquiry {
  const Inquiry({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.date,
    this.answer,
    this.answeredDate,
  });

  final String id;
  final InquiryType type;
  final String title;
  final String body;
  final String date;
  final String? answer;
  final String? answeredDate;

  bool get answered => answer != null;
}

/// 문의 작성 값.
class InquiryInput {
  const InquiryInput({required this.type, required this.title, required this.body});

  final InquiryType type;
  final String title;
  final String body;
}
