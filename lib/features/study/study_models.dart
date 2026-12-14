/// 학습 방식 (`QUIZ_MODE`).
enum StudyMode {
  flashcard('플래시카드', '뒤집어 보며 알아요·몰라요로 나눠요', 'XP 없음 · 훑어보기용'),
  choice('4지선다', '보기 4개 중에서 정답을 골라요', '정답당 +1 XP'),
  typing('직접 입력', '정답을 직접 써서 맞혀요', '정답당 +2 XP');

  const StudyMode(this.label, this.description, this.reward);

  final String label;
  final String description;
  final String reward;
}

/// 출제 방향 (`QUIZ_DIRECTION`).
enum QuizDirection {
  enToKo('영어 보고 뜻 맞히기'),
  koToEn('뜻 보고 영어 맞히기');

  const QuizDirection(this.label);

  final String label;
}

/// 학습 설정 화면에 보여 줄 단어팩 정보.
class StudySetupData {
  const StudySetupData({required this.packTitle, required this.wordCount});

  final String packTitle;
  final int wordCount;
}

/// 학습 시작 옵션.
class StudyOptions {
  const StudyOptions({required this.mode, required this.direction, required this.count, required this.shuffle});

  final StudyMode mode;
  final QuizDirection direction;

  /// 문항 수. null이면 전체.
  final int? count;
  final bool shuffle;
}

/// 학습 중 한 문항 (4지선다·직접 입력).
class StudyQuestion {
  const StudyQuestion({
    required this.number,
    required this.total,
    required this.contextLabel,
    required this.instruction,
    required this.prompt,
    this.hint,
    this.choices = const [],
  });

  /// 1부터.
  final int number;
  final int total;

  /// 진행 막대 아래 한 줄. 예: `수능 필수 영단어 Day 12 · 4지선다`.
  final String contextLabel;

  /// 예: `알맞은 뜻을 고르세요`, `뜻을 써 보세요`.
  final String instruction;

  /// 문제 단어나 뜻.
  final String prompt;

  /// 예: `파생어 adaptation · adaptive`.
  final String? hint;

  /// 4지선다 보기. 직접 입력이면 비어 있다.
  final List<String> choices;
}

/// 답을 낸 뒤 서버가 돌려준 채점 결과.
class AnswerFeedback {
  const AnswerFeedback({required this.correct, required this.correctAnswer, this.selectedIndex, this.correctIndex, this.example});

  final bool correct;

  /// 직접 입력에서 보여 줄 정답.
  final String correctAnswer;

  /// 4지선다에서 고른 보기와 정답 보기 (0부터).
  final int? selectedIndex;
  final int? correctIndex;

  /// 예문.
  final String? example;
}

/// 플래시카드 한 장.
class Flashcard {
  const Flashcard({
    required this.number,
    required this.total,
    required this.contextLabel,
    required this.frontLabel,
    required this.front,
    required this.back,
    this.example,
  });

  final int number;
  final int total;
  final String contextLabel;

  /// 앞면 위 작은 글씨. 예: `영어`.
  final String frontLabel;
  final String front;
  final String back;
  final String? example;
}

/// 결과 화면의 단어 한 줄.
class StudyResultWord {
  const StudyResultWord({required this.term, required this.meaning, required this.correct});

  final String term;
  final String meaning;
  final bool correct;
}

/// 학습 결과.
class StudyResult {
  const StudyResult({
    required this.contextLabel,
    required this.correctCount,
    required this.wrongCount,
    required this.xpGained,
    required this.words,
  });

  final String contextLabel;
  final int correctCount;
  final int wrongCount;
  final int xpGained;
  final List<StudyResultWord> words;

  int get accuracy {
    final total = correctCount + wrongCount;
    return total == 0 ? 0 : (correctCount * 100 / total).round();
  }
}
