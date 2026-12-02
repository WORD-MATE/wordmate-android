/// 단어팩 목록의 한 장 (`PackSummary`).
class WordPackSummary {
  const WordPackSummary({
    required this.id,
    required this.title,
    required this.wordCount,
    required this.progress,
    this.description,
    this.shared = false,
  });

  final String id;
  final String title;
  final String? description;
  final int wordCount;

  /// 암기 완료 비율 0~1.
  final double progress;

  /// 내 단어팩을 공유 중인지.
  final bool shared;
}

/// 기본 단어팩 분류 (`GET /packs/categories`).
class WordPackCategory {
  const WordPackCategory({required this.id, required this.name});

  final String id;

  /// 예: `수능`.
  final String name;
}

/// 단어의 암기 상태.
enum MemoryStatus {
  newWord('새 단어'),
  learning('학습 중'),
  memorized('암기 완료');

  const MemoryStatus(this.label);

  final String label;
}

/// 단어팩 상세 (`PackDetail`).
class WordPackDetail {
  const WordPackDetail({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.editable,
    required this.statusCounts,
    this.shareUrl,
  });

  final String id;
  final String title;

  /// 제목 아래 한 줄. 예: `내 단어팩 · 24단어 · 수행평가 전에 다시 볼 것`.
  final String subtitle;

  /// 내 단어팩이면 true: 공유·수정·삭제와 단어 추가·수정·삭제.
  final bool editable;

  final Map<MemoryStatus, int> statusCounts;

  /// 공유 중일 때 링크.
  final String? shareUrl;

  int get totalCount => statusCounts.values.fold(0, (a, b) => a + b);
}

/// 단어 한 개.
class WordItem {
  const WordItem({
    required this.id,
    required this.term,
    required this.meaning,
    required this.status,
    this.starred = false,
  });

  final String id;
  final String term;

  /// 뜻 여러 개는 `, `로 이어 둔다.
  final String meaning;
  final MemoryStatus status;
  final bool starred;
}
