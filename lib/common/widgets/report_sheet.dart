import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';

/// 신고 사유 하나.
class ReportReason {
  const ReportReason({required this.code, required this.label, this.needsDetail = false});

  /// 서버로 보내는 값 (`REPORT_REASON`). 서버에 따로 없는 사유는 `OTHER`로 보내고 [label]을 내용 앞에 붙인다.
  final String code;

  /// 예: `욕설·혐오 등 부적절한 단어나 뜻`.
  final String label;

  /// 자세한 이유를 꼭 써야 하는지 (`기타`).
  final bool needsDetail;

  /// Figma `단어팩 신고`의 사유들.
  static const wordPack = [
    ReportReason(code: 'INAPPROPRIATE_CONTENT', label: '욕설·혐오 등 부적절한 단어나 뜻'),
    ReportReason(code: 'OTHER', label: '틀린 뜻·오타'),
    ReportReason(code: 'OTHER', label: '광고·도배'),
    ReportReason(code: 'OTHER', label: '기타', needsDetail: true),
  ];

  /// Figma 대결 `신고`의 사유들.
  static const battle = [
    ReportReason(code: 'CHEATING', label: '부정 행위 (매크로·비정상적으로 빠른 정답)'),
    ReportReason(code: 'OFFENSIVE_REACTION', label: '불쾌한 리액션'),
    ReportReason(code: 'INAPPROPRIATE_CONTENT', label: '부적절한 단어팩·단어'),
    ReportReason(code: 'OTHER', label: '기타', needsDetail: true),
  ];
}

/// 신고 결과: 사유와 자세한 내용.
typedef ReportInput = ({ReportReason reason, String detail});

/// Figma `단어팩 신고` · `신고하기 버튼 활성화` 시트.
///
/// 사유를 고르면(기타는 이유까지 쓰면) `신고하기`가 켜진다. 취소하면 null.
Future<ReportInput?> showReportSheet(
  BuildContext context, {
  required String title,
  List<ReportReason> reasons = ReportReason.wordPack,
}) {
  return showAppSheet<ReportInput>(context, builder: (context) => ReportForm(title: title, reasons: reasons));
}

class ReportForm extends StatefulWidget {
  const ReportForm({super.key, required this.title, required this.reasons});

  final String title;
  final List<ReportReason> reasons;

  @override
  State<ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<ReportForm> {
  ReportReason? _reason;
  final _detail = TextEditingController();

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  bool get _ready => _reason != null && (!_reason!.needsDetail || _detail.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(widget.title, style: AppText.title18)),
          Gap.h(AppSpacing.s8),
          Text('신고 사유를 골라 주세요.\n신고한 사람은 상대에게 알려지지 않아요.',
              style: AppText.body13.copyWith(color: AppColors.textSecondary)),
          Gap.h(AppSpacing.s16),
          for (final r in widget.reasons)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s6),
              child: AppRadioTile<ReportReason>(
                value: r,
                groupValue: _reason,
                label: r.label,
                onChanged: (v) => setState(() => _reason = v),
              ),
            ),
          Gap.h(AppSpacing.s8),
          AppTextArea(
            controller: _detail,
            hintText: _reason?.needsDetail ?? false ? '이유' : '자세한 내용 (선택)',
            maxLength: 300,
            onChanged: (_) => setState(() {}),
          ),
          Gap.h(AppSpacing.s16),
          AppButton(
            label: '신고하기',
            variant: AppButtonVariant.danger,
            expanded: true,
            onPressed: _ready ? () => Navigator.of(context).pop((reason: _reason!, detail: _detail.text.trim())) : null,
          ),
          Gap.h(AppSpacing.s8),
          AppButton(
            label: '취소',
            variant: AppButtonVariant.secondary,
            expanded: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
