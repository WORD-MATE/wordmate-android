import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// Figma App-학생 `추가 페이지` · `추가` · `예시보기`.
///
/// 한 줄에 한 단어씩 입력하면 아래 미리보기에 바로 보이고 `N개 추가하기`로 보낸다.
/// CSV·엑셀 파일과 단어장 사진 가져오기는 [onImportFile] · [onImportPhoto]로 알린다.
class WordAddScreen extends StatefulWidget {
  const WordAddScreen({
    super.key,
    required this.onBack,
    required this.onAdd,
    required this.onImportFile,
    required this.onImportPhoto,
    this.adding = false,
    this.initialText,
  });

  final VoidCallback onBack;
  final ValueChanged<List<AppWordEntry>> onAdd;
  final VoidCallback onImportFile;
  final VoidCallback onImportPhoto;
  final bool adding;

  /// 파일·사진에서 읽어 온 내용을 채워 넣을 때.
  final String? initialText;

  @override
  State<WordAddScreen> createState() => _WordAddScreenState();
}

class _WordAddScreenState extends State<WordAddScreen> {
  late final _input = TextEditingController(text: widget.initialText);
  bool _showExample = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = parseBulkWords(_input.text);
    return Scaffold(
      appBar: AppTopBar.back(title: '단어 추가', onBack: widget.onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
        children: [
          AppBulkWordInput(
            controller: _input,
            onChanged: (_) => setState(() {}),
            onShowExample: () => setState(() => _showExample = !_showExample),
          ),
          if (_showExample) ...[
            Gap.h(AppSpacing.s8),
            const _ExampleBox(),
          ],
          Gap.h(AppSpacing.s16),
          const Divider(),
          Gap.h(AppSpacing.s16),
          AppImportOptions(onImportFile: widget.onImportFile, onImportPhoto: widget.onImportPhoto),
          Gap.h(AppSpacing.s24),
          AppWordAddPreview(
            entries: entries,
            onAdd: widget.adding ? null : () => widget.onAdd(entries),
          ),
        ],
      ),
    );
  }
}

/// `예시 보기`를 누르면 입력 위에 보이는 입력 예.
class _ExampleBox extends StatelessWidget {
  const _ExampleBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
      child: Text(
        'apple / 사과, 능금\ntake off / 이륙하다, 벗다\nhabit, 습관',
        style: AppText.body13.copyWith(color: AppColors.textSecondary, height: 1.7),
      ),
    );
  }
}

/// 한 줄에 한 단어: 처음 나오는 `/` 또는 `,` 앞이 영어, 뒤가 뜻.
///
/// 뜻은 `,`로 나눠 최대 5개까지 남긴다. 영어나 뜻이 비면 건너뛴다.
List<AppWordEntry> parseBulkWords(String text) {
  final entries = <AppWordEntry>[];
  for (final raw in text.split('\n')) {
    final line = raw.trim();
    final cut = line.indexOf(RegExp('[/,]'));
    if (cut <= 0) continue;
    final term = line.substring(0, cut).trim();
    final meanings = line
        .substring(cut + 1)
        .split(RegExp('[,/]'))
        .map((m) => m.trim())
        .where((m) => m.isNotEmpty)
        .take(5)
        .toList();
    if (term.isEmpty || meanings.isEmpty) continue;
    entries.add((term: term, meaning: meanings.join(', ')));
  }
  return entries;
}
