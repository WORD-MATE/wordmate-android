import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'terms_models.dart';

/// Figma App-학생 `자세히 보기` — 약관 전문과 아래 `동의하기`.
///
/// 마이페이지의 `약관, 개인정보 처리방침`에서도 [onAgree] 없이 쓴다.
class PolicyDetailScreen extends StatelessWidget {
  const PolicyDetailScreen({super.key, required this.state, required this.onBack, this.onAgree, this.onRetry});

  final ViewState<PolicyDocument> state;
  final VoidCallback onBack;

  /// 있으면 아래에 `동의하기` 버튼.
  final VoidCallback? onAgree;

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '', onBack: onBack),
      body: ViewStateBuilder<PolicyDocument>(
        state: state,
        onRetry: onRetry,
        builder: (context, doc) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s12, AppSpacing.s20, AppSpacing.s24),
          children: [
            Semantics(header: true, child: Text(doc.title, style: AppText.title22)),
            Gap.h(AppSpacing.s20),
            for (final section in parsePolicySections(doc.content))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s20),
                child: section.title == null
                    ? Text(section.body, style: AppText.body13.copyWith(color: AppColors.textSecondary))
                    : AppTermsSection(title: section.title!, body: section.body),
              ),
          ],
        ),
      ),
      bottomNavigationBar: onAgree == null || state.dataOrNull == null
          ? null
          : AppBottomCta(children: [AppButton(label: '동의하기', expanded: true, onPressed: onAgree)]),
    );
  }
}

/// 약관 마크다운을 `#`/`##` 소제목 단위로 나눈다. 소제목 없는 앞부분은 제목 없는 구획.
List<({String? title, String body})> parsePolicySections(String markdown) {
  final sections = <({String? title, String body})>[];
  String? title;
  final body = StringBuffer();
  void flush() {
    final text = body.toString().trim();
    if (title != null || text.isNotEmpty) sections.add((title: title, body: text));
    body.clear();
  }

  for (final line in markdown.split('\n')) {
    final heading = RegExp(r'^#{1,3}\s+(.*)$').firstMatch(line.trim());
    if (heading != null) {
      flush();
      title = heading.group(1);
    } else {
      body.writeln(line);
    }
  }
  flush();
  return sections;
}
