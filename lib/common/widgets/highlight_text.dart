import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// 문장 안의 `[[단어]]`를 연두 밑줄 형광펜(그라데이션 02)으로 칠한다.
///
/// Figma 로그인 화면의 `겨루고`, 홈 히어로의 `10개만`처럼 강조할 때 쓴다.
/// ```dart
/// HighlightText('단어로 [[겨루고]] 성장하기', style: AppText.title20)
/// ```
class HighlightText extends StatelessWidget {
  const HighlightText(this.text, {super.key, required this.style, this.textAlign});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  static final _mark = RegExp(r'\[\[(.+?)\]\]');

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _mark.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.limeFadeIn),
          child: Text(m.group(1)!, style: style),
        ),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(style: style, children: spans),
      textAlign: textAlign,
      semanticsLabel: text.replaceAllMapped(_mark, (m) => m.group(1)!),
    );
  }
}

/// [sentence]에서 [keywords]에 든 단어(대소문자 무시)에 밑줄을 긋는다.
List<TextSpan> underlineKeywords(String sentence, List<String> keywords) {
  if (keywords.isEmpty) return [TextSpan(text: sentence)];
  final pattern = RegExp(keywords.map(RegExp.escape).join('|'), caseSensitive: false);
  final spans = <TextSpan>[];
  var last = 0;
  for (final m in pattern.allMatches(sentence)) {
    if (m.start > last) spans.add(TextSpan(text: sentence.substring(last, m.start)));
    spans.add(TextSpan(text: m.group(0), style: const TextStyle(decoration: TextDecoration.underline)));
    last = m.end;
  }
  if (last < sentence.length) spans.add(TextSpan(text: sentence.substring(last)));
  return spans;
}
