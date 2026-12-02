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
