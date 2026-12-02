import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'terms_models.dart';

/// Figma App-학생 `회원가입 첫 화면` · `필수만 누름` · `전체동의`.
///
/// 인사말 · `전체 동의하기` · 약관 줄 · 아래 `동의하고 시작하기`(필수를 모두 고르면 활성).
class TermsAgreementScreen extends StatefulWidget {
  const TermsAgreementScreen({
    super.key,
    required this.state,
    required this.onSubmit,
    required this.onOpenPolicy,
    this.onBack,
    this.onRetry,
    this.submitting = false,
  });

  final ViewState<TermsAgreementData> state;

  /// 고른 약관 ID들.
  final ValueChanged<Set<String>> onSubmit;

  final ValueChanged<PolicySummary> onOpenPolicy;
  final VoidCallback? onBack;
  final VoidCallback? onRetry;
  final bool submitting;

  @override
  State<TermsAgreementScreen> createState() => _TermsAgreementScreenState();
}

class _TermsAgreementScreenState extends State<TermsAgreementScreen> {
  final _agreed = <String>{};

  @override
  Widget build(BuildContext context) {
    final data = widget.state.dataOrNull;
    final policies = data?.policies ?? const <PolicySummary>[];
    final allAgreed = policies.isNotEmpty && policies.every((p) => _agreed.contains(p.id));
    final requiredAgreed = policies.where((p) => p.required).every((p) => _agreed.contains(p.id));

    return Scaffold(
      appBar: widget.onBack == null ? null : AppTopBar.back(title: '', onBack: widget.onBack!),
      body: ViewStateBuilder<TermsAgreementData>(
        state: widget.state,
        onRetry: widget.onRetry,
        builder: (context, data) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s12, AppSpacing.s20, AppSpacing.s20),
          children: [
            Text('${data.userName}님, 환영해요!\n약관에 동의해 주세요', style: AppText.title22),
            Gap.h(AppSpacing.s24),
            _AgreeAllRow(
              checked: allAgreed,
              onChanged: (v) => setState(() => v ? _agreed.addAll(policies.map((p) => p.id)) : _agreed.clear()),
            ),
            Gap.h(AppSpacing.s8),
            for (final p in policies)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.s12),
                child: AppTermsRow(
                  label: p.label,
                  checked: _agreed.contains(p.id),
                  onChanged: (v) => setState(() => v ? _agreed.add(p.id) : _agreed.remove(p.id)),
                  onOpen: () => widget.onOpenPolicy(p),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: data == null
          ? null
          : AppBottomCta(children: [
              AppButton(
                label: '동의하고 시작하기',
                expanded: true,
                onPressed: requiredAgreed && !widget.submitting ? () => widget.onSubmit(Set.of(_agreed)) : null,
              ),
            ]),
    );
  }
}

/// `전체 동의하기` — 카드배경(모두 고르면 비활성배경) · 반경 8 · 높이 52 · 좌우 12.
class _AgreeAllRow extends StatelessWidget {
  const _AgreeAllRow({required this.checked, required this.onChanged});

  final bool checked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Material(
        color: checked ? AppColors.surfaceDisabled : AppColors.surface,
        borderRadius: AppRadius.all(AppRadius.r8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!checked),
          child: SizedBox(
            height: 52,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              child: Row(
                spacing: AppSpacing.s10,
                children: [
                  AppCheckbox(value: checked, onChanged: onChanged),
                  Text('전체 동의하기', style: AppText.body14.bold),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
