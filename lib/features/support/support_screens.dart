import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/menu_list.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import '../auth/terms_models.dart';
import 'support_models.dart';

/// Figma App-학생 `공지` — 고정 공지 먼저, 새 공지 점.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key, required this.state, required this.onBack, required this.onOpen, this.onRetry});

  final ViewState<List<NoticeSummary>> state;
  final VoidCallback onBack;
  final ValueChanged<NoticeSummary> onOpen;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '공지사항', onBack: onBack),
      body: ViewStateBuilder<List<NoticeSummary>>(
        state: state,
        onRetry: onRetry,
        isEmpty: (l) => l.isEmpty,
        empty: const AppEmptyView(icon: AppIcons.notice, title: '아직 공지가 없어요'),
        builder: (context, list) {
          final sorted = [...list.where((n) => n.pinned), ...list.where((n) => !n.pinned)];
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < sorted.length; i++) ...[
                      if (i > 0) const Divider(indent: AppSpacing.s16, endIndent: AppSpacing.s16),
                      _NoticeRow(notice: sorted[i], onTap: () => onOpen(sorted[i])),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.notice, required this.onTap});

  final NoticeSummary notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = notice;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  Row(
                    spacing: AppSpacing.s6,
                    children: [
                      if (n.pinned) const AppTag('고정', background: AppColors.primary, foreground: AppColors.onPrimary),
                      Flexible(child: Text(n.title, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (n.isNew)
                        Semantics(
                          label: '새 공지',
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                          ),
                        ),
                    ],
                  ),
                  Text(n.date, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// Figma App-학생 공지 `단건 조회`.
class NoticeDetailScreen extends StatelessWidget {
  const NoticeDetailScreen({super.key, required this.state, required this.onBack, this.onRetry});

  final ViewState<NoticeDetail> state;
  final VoidCallback onBack;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '공지사항', onBack: onBack),
      body: ViewStateBuilder<NoticeDetail>(
        state: state,
        onRetry: onRetry,
        builder: (context, n) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s32),
          children: [
            if (n.pinned)
              const Align(
                alignment: Alignment.centerLeft,
                child: AppTag('고정', background: AppColors.primary, foreground: AppColors.onPrimary),
              ),
            Gap.h(AppSpacing.s6),
            Text(n.title, style: AppText.title20),
            Gap.h(AppSpacing.s6),
            Text(n.date, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
            const Divider(height: AppSpacing.s32),
            Text(n.body, style: AppText.body14.copyWith(color: AppColors.textSecondary, height: 1.7)),
          ],
        ),
      ),
    );
  }
}

/// Figma App-학생 `FAQ · 1:1 문의` — 자주 묻는 질문 / 1:1 문의(작성 · 문의 유형 · 내 문의 · 답변).
class SupportScreen extends StatefulWidget {
  const SupportScreen({
    super.key,
    required this.faqs,
    required this.inquiries,
    required this.onBack,
    required this.onSubmit,
    this.submitting = false,
    this.onRetry,
    this.initialTab = 0,
  });

  final ViewState<List<FaqEntry>> faqs;
  final ViewState<List<Inquiry>> inquiries;
  final VoidCallback onBack;
  final ValueChanged<InquiryInput> onSubmit;
  final bool submitting;
  final VoidCallback? onRetry;
  final int initialTab;

  static const minBody = 10;
  static const maxBody = 1000;

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  late int _tab = widget.initialTab;
  bool _writing = false;
  InquiryType? _type;
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _valid =>
      _type != null && _title.text.trim().isNotEmpty && _body.text.trim().length >= SupportScreen.minBody;

  void _reset() {
    _type = null;
    _title.clear();
    _body.clear();
    _writing = false;
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.inquiries.dataOrNull?.length;
    return Scaffold(
      appBar: AppTopBar.back(title: 'FAQ · 1:1 문의', onBack: widget.onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
        children: [
          AppSegmentedTab(
            labels: ['자주 묻는 질문', count == null ? '1:1 문의' : '1:1 문의 $count'],
            selectedIndex: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          Gap.h(AppSpacing.s16),
          if (_tab == 0)
            ViewStateBuilder<List<FaqEntry>>(
              state: widget.faqs,
              onRetry: widget.onRetry,
              isEmpty: (l) => l.isEmpty,
              empty: const AppEmptyView(title: '등록된 질문이 없어요'),
              builder: (context, list) => Column(
                spacing: AppSpacing.s8,
                children: [for (final f in list) AppFaqItem(question: f.question, answer: f.answer)],
              ),
            )
          else if (_writing)
            _form()
          else ...[
            AppButton(label: '문의하기', leadingIcon: AppIcons.plus, onPressed: () => setState(() => _writing = true)),
            Gap.h(AppSpacing.s16),
            ViewStateBuilder<List<Inquiry>>(
              state: widget.inquiries,
              onRetry: widget.onRetry,
              isEmpty: (l) => l.isEmpty,
              empty: const AppEmptyView(
                icon: AppIcons.support,
                title: '아직 남긴 문의가 없어요',
                message: '궁금한 점이나 불편한 점을 알려 주세요.',
              ),
              builder: (context, list) => Column(
                spacing: AppSpacing.s8,
                children: [for (final q in list) InquiryCard(inquiry: q)],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _form() {
    final len = _body.text.trim().length;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s14,
        children: [
          AppFormField(
            label: '문의 유형',
            field: PopupMenuButton<InquiryType>(
              tooltip: '문의 유형 고르기',
              onSelected: (t) => setState(() => _type = t),
              itemBuilder: (_) => [for (final t in InquiryType.values) PopupMenuItem(value: t, child: Text(t.label))],
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _type?.label ?? '선택해 주세요',
                        style: AppText.body14.copyWith(color: _type == null ? AppColors.textTertiary : AppColors.textPrimary),
                      ),
                    ),
                    const AppIcon(AppIcons.chevronDown, size: 16, color: AppColors.textTertiary),
                  ],
                ),
              ),
            ),
          ),
          AppFormField(
            label: '제목',
            field: AppTextField(
              controller: _title,
              hintText: '어떤 문제인지 짧게 적어 주세요',
              maxLength: 50,
              onChanged: (_) => setState(() {}),
            ),
          ),
          AppFormField(
            label: '내용',
            helperText: '$len / ${SupportScreen.maxBody} · ${SupportScreen.minBody}자 이상',
            field: AppTextArea(
              controller: _body,
              hintText: '언제, 어느 화면에서, 어떤 기기로 썼는지 적어 주면 더 빨리 도와드릴 수 있어요',
              minLines: 5,
              maxLines: 8,
              maxLength: SupportScreen.maxBody,
              onChanged: (_) => setState(() {}),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: AppSpacing.s8,
            children: [
              AppChipButton(
                label: '취소',
                variant: AppChipButtonVariant.plain,
                size: AppChipButtonSize.large,
                onPressed: () => setState(_reset),
              ),
              AppChipButton(
                label: '보내기',
                variant: _valid ? AppChipButtonVariant.primary : AppChipButtonVariant.filled,
                size: AppChipButtonSize.large,
                onPressed: !_valid || widget.submitting
                    ? null
                    : () {
                        widget.onSubmit(InquiryInput(type: _type!, title: _title.text.trim(), body: _body.text.trim()));
                        setState(_reset);
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 내 문의 한 건 — 유형 · 답변 상태 · 본문, 답변이 있으면 아래에.
class InquiryCard extends StatefulWidget {
  const InquiryCard({super.key, required this.inquiry});

  final Inquiry inquiry;

  @override
  State<InquiryCard> createState() => _InquiryCardState();
}

class _InquiryCardState extends State<InquiryCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.inquiry;
    return AppCard(
      onTap: () => setState(() => _open = !_open),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s6,
        children: [
          Row(
            spacing: AppSpacing.s6,
            children: [
              AppTag(q.type.label),
              if (q.answered)
                const AppTag('답변 완료', background: AppColors.primary, foreground: AppColors.onPrimary)
              else
                const AppTag('답변 대기'),
              const Spacer(),
              Text(q.date, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            ],
          ),
          Text(q.title, style: AppText.body14.bold),
          if (_open) ...[
            Text(q.body, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
            if (q.answered)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: AppSpacing.s4),
                padding: const EdgeInsets.all(AppSpacing.s12),
                decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    Text(
                      q.answeredDate == null ? 'WORD MATE 답변' : 'WORD MATE 답변 · ${q.answeredDate}',
                      style: AppText.caption11.bold.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(q.answer!, style: AppText.body13),
                  ],
                ),
              )
            else
              Text('답변이 오면 알림으로 알려 드려요.', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
          ],
        ],
      ),
    );
  }
}

/// Figma App-학생 `약관` — 약관 목록. 누르면 약관 자세히 보기으로.
class PoliciesScreen extends StatelessWidget {
  const PoliciesScreen({super.key, required this.state, required this.onBack, required this.onOpen, this.onRetry});

  final ViewState<List<PolicySummary>> state;
  final VoidCallback onBack;
  final ValueChanged<PolicySummary> onOpen;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '약관 · 개인정보처리방침', onBack: onBack),
      body: ViewStateBuilder<List<PolicySummary>>(
        state: state,
        onRetry: onRetry,
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
          children: [
            MenuGroup(children: [for (final p in list) MenuRow(title: p.title, onTap: () => onOpen(p))]),
          ],
        ),
      ),
    );
  }
}
