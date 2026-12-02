import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// Figma App-학생 `수정 모달` — 영어·뜻을 고쳐 `저장`. 취소하면 null.
Future<AppWordEntry?> showWordEditSheet(BuildContext context, {required String term, required String meaning}) {
  return showAppSheet<AppWordEntry>(
    context,
    builder: (context) => _TwoFieldForm(
      title: '단어 수정',
      firstLabel: '영어',
      first: term,
      secondLabel: '뜻',
      second: meaning,
      secondHelper: '여러 뜻은 쉼표(,)로 나눠요. 최대 5개.',
      secondRequired: true,
      submitLabel: '저장',
      onSubmit: (a, b) => Navigator.of(context).pop((term: a, meaning: b)),
    ),
  );
}

/// 새 단어팩 만들기·이름 바꾸기. 취소하면 null.
Future<({String name, String description})?> showWordPackFormSheet(
  BuildContext context, {
  String name = '',
  String description = '',
}) {
  final creating = name.isEmpty;
  return showAppSheet<({String name, String description})>(
    context,
    builder: (context) => _TwoFieldForm(
      title: creating ? '새 단어팩' : '단어팩 수정',
      firstLabel: '이름',
      first: name,
      secondLabel: '설명 (선택)',
      second: description,
      secondRequired: false,
      submitLabel: creating ? '만들기' : '저장',
      onSubmit: (a, b) => Navigator.of(context).pop((name: a, description: b)),
    ),
  );
}

/// Figma App-학생 `삭제 모달`. 삭제하면 true.
Future<bool> showWordPackDeleteSheet(BuildContext context, {required String title, required int wordCount}) {
  return showAppConfirmSheet(
    context,
    title: "'$title'을 삭제할까요?",
    message: '단어 $wordCount개가 함께 삭제되고 복구할 수 없어요.\n공유 중이었다면 공유 링크도 더는 열리지 않아요.',
    confirmLabel: '삭제',
    cancelLabel: '취소',
    destructive: true,
  );
}

class _TwoFieldForm extends StatefulWidget {
  const _TwoFieldForm({
    required this.title,
    required this.firstLabel,
    required this.first,
    required this.secondLabel,
    required this.second,
    required this.secondRequired,
    required this.submitLabel,
    required this.onSubmit,
    this.secondHelper,
  });

  final String title;
  final String firstLabel;
  final String first;
  final String secondLabel;
  final String second;
  final String? secondHelper;
  final bool secondRequired;
  final String submitLabel;
  final void Function(String first, String second) onSubmit;

  @override
  State<_TwoFieldForm> createState() => _TwoFieldFormState();
}

class _TwoFieldFormState extends State<_TwoFieldForm> {
  late final _a = TextEditingController(text: widget.first);
  late final _b = TextEditingController(text: widget.second);

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  bool get _ready => _a.text.trim().isNotEmpty && (!widget.secondRequired || _b.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Semantics(header: true, child: Text(widget.title, style: AppText.title18)),
          AppFormField(
            label: widget.firstLabel,
            field: AppTextField(controller: _a, autofocus: true, onChanged: (_) => setState(() {})),
          ),
          AppFormField(
            label: widget.secondLabel,
            helperText: widget.secondHelper,
            field: AppTextField(controller: _b, onChanged: (_) => setState(() {})),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              AppButton(
                label: widget.submitLabel,
                expanded: true,
                onPressed: _ready ? () => widget.onSubmit(_a.text.trim(), _b.text.trim()) : null,
              ),
              AppButton(
                label: '취소',
                variant: AppButtonVariant.secondary,
                expanded: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
