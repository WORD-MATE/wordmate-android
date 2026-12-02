import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/gradients.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';
import '../controls/app_chip_button.dart';
import '../controls/app_text_field.dart';
import 'app_card.dart';

/// Figma `App/Word-pack/Import-options` — 파일·사진으로 단어 한꺼번에 가져오기.
///
/// 위 테두리, 제목(Caption 12 Bold) · 버튼 두 개(높이 36) · 안내(Caption 11, 흐린문자). 간격 10.
class AppImportOptions extends StatelessWidget {
  const AppImportOptions({
    super.key,
    required this.onImportFile,
    required this.onImportPhoto,
    this.title = '한꺼번에 가져오기',
    this.helperText = '첫 칸은 영어, 다음 칸부터 뜻. 사진은 영어와 뜻이 한 줄씩 보이게 찍어 주세요. 5MB·300개까지.',
  });

  final String title;
  final String? helperText;
  final VoidCallback onImportFile;
  final VoidCallback onImportPhoto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.s16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s10,
        children: [
          Text(title, style: AppText.caption12.bold),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              AppChipButton(label: 'CSV·엑셀 파일', icon: AppIcons.fileImport, size: AppChipButtonSize.large, onPressed: onImportFile),
              AppChipButton(label: '단어장 사진', icon: AppIcons.camera, size: AppChipButtonSize.large, onPressed: onImportPhoto),
            ],
          ),
          if (helperText != null) Text(helperText!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

/// Figma `App/Word-pack/Bulk-input` — 여러 단어를 한 번에 붙여 넣는 입력.
///
/// 안내(Caption 12, 보조문자)와 `예시 보기 ⌄` · 입력 영역(최소 8줄) · 아래 안내(Caption 11).
class AppBulkWordInput extends StatelessWidget {
  const AppBulkWordInput({
    super.key,
    this.controller,
    this.onChanged,
    this.onShowExample,
    this.instruction = '한 줄에 한 단어씩, 영어와 뜻 사이를 / 나 , 로 나눠 주세요.',
    this.hintText = '영어 / 뜻',
    this.helperText = '여러 단어 표현도 그대로 입력할 수 있어요. 뜻은 최대 5개.',
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onShowExample;
  final String instruction;
  final String hintText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s8,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s12,
          children: [
            Expanded(
              child: Text(instruction, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
            ),
            if (onShowExample != null)
              InkWell(
                onTap: onShowExample,
                borderRadius: AppRadius.all(AppRadius.r4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.s2,
                  children: [
                    Text('예시 보기', style: AppText.caption12.semiBold.copyWith(color: AppColors.textSecondary)),
                    const AppIcon(AppIcons.chevronDown, size: 14, color: AppColors.textSecondary),
                  ],
                ),
              ),
          ],
        ),
        AppTextArea(controller: controller, onChanged: onChanged, hintText: hintText, minLines: 6, maxLines: 12),
        if (helperText != null) Text(helperText!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
      ],
    );
  }
}

/// [AppWordAddPreview]에 보여 줄 단어 하나.
typedef AppWordEntry = ({String term, String meaning});

/// Figma `App/Word-pack/Add-preview` — 붙여 넣은 단어 미리보기와 추가 버튼.
///
/// 카드배경 · 안쪽 20. `미리보기`(Body 14 Bold) · `N개 추가 가능`(Caption 11), 단어(Body 14 Bold)와 뜻(Caption 12)
/// 사이 테두리, 아래 대표색 버튼 `N개 추가하기`.
class AppWordAddPreview extends StatelessWidget {
  const AppWordAddPreview({super.key, required this.entries, required this.onAdd, this.title = '미리보기'});

  final String title;
  final List<AppWordEntry> entries;

  /// null이면 버튼 비활성.
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final count = entries.length;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(header: true, child: Text(title, style: AppText.body14.bold)),
              ),
              Text('$count개 추가 가능', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            ],
          ),
          Gap.h(AppSpacing.s8),
          for (var i = 0; i < count; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
              decoration: i == count - 1
                  ? null
                  : const BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.border)),
                    ),
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entries[i].term, style: AppText.body14.bold),
                    Text(entries[i].meaning, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ),
          Gap.h(AppSpacing.s12),
          AppButton(label: '$count개 추가하기', expanded: true, onPressed: count == 0 ? null : onAdd),
        ],
      ),
    );
  }
}

/// Figma `App/Cards/Wrong-note` (+ `-graduated`) — 오답노트 카드 한 장.
///
/// 카드배경 · 반경 8 · 안쪽 14. 문제 방식 꼬리표 · 단어(Title 16 ExtraBold) · 뜻(Caption 12) ·
/// 틀린 횟수(오류색 `✕ 3회`)와 출처·날짜(Caption 11). 졸업한 카드는 `졸업` 꼬리표와 졸업일.
class AppWrongNoteCard extends StatelessWidget {
  const AppWrongNoteCard({
    super.key,
    required this.quizType,
    required this.term,
    required this.meaning,
    required this.wrongCount,
    required this.footnote,
    this.graduated = false,
    this.selected,
    this.onSelectedChanged,
    this.onTap,
  });

  /// 예: `영어 4지선다`.
  final String quizType;
  final String term;
  final String meaning;
  final int wrongCount;

  /// 예: `학습 · 11.08`, `11.06 졸업`.
  final String footnote;

  final bool graduated;

  /// null이 아니면 오른쪽 위에 선택 원을 그린다 (`Wrong-notes/Selection`).
  final bool? selected;
  final ValueChanged<bool>? onSelectedChanged;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected == true ? AppColors.surfaceDisabled : AppColors.surface,
      borderRadius: AppRadius.all(AppRadius.r8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap ?? (selected == null ? null : () => onSelectedChanged?.call(!selected!)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s6,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: AppSpacing.s6,
                      runSpacing: AppSpacing.s4,
                      children: [
                        AppTag(quizType),
                        if (graduated)
                          const AppTag(
                            '졸업',
                            leading: AppIcon(AppIcons.graduated, size: 12),
                            background: Colors.transparent,
                            foreground: AppColors.textPrimary,
                          ),
                      ],
                    ),
                  ),
                  if (selected != null)
                    Semantics(
                      checked: selected,
                      label: '$term 선택',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onSelectedChanged == null ? null : () => onSelectedChanged!(!selected!),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected! ? Palette.lime02 : null,
                            border: selected! ? null : Border.all(color: AppColors.borderInput, width: 1.5),
                          ),
                          child: selected! ? const AppIcon(AppIcons.check, size: 12, color: Palette.gray01) : null,
                        ),
                      ),
                    ),
                ],
              ),
              Gap.h(AppSpacing.s10),
              Text(term, style: AppText.title16.extraBold),
              Text(meaning, style: AppText.caption12.copyWith(color: AppColors.textSecondary), maxLines: 2),
              Gap.h(AppSpacing.s12),
              if (graduated)
                Text('틀린 횟수 $wrongCount회', style: AppText.caption11.copyWith(color: AppColors.textTertiary))
              else
                Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: AppIcon(AppIcons.close, size: 12, color: AppColors.error),
                      ),
                      TextSpan(
                        text: ' $wrongCount회',
                        style: AppText.caption12.bold.copyWith(color: AppColors.error),
                      ),
                    ],
                  ),
                  semanticsLabel: '$wrongCount회 틀림',
                ),
              Text(footnote, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma `App/Cards/Wrong-notes/Dropdowns`의 칸 하나 — 누르면 고르는 목록이 열리는 필터.
///
/// 보조배경 · 반경 4 · 높이 34 · 좌우 12. 이름 Body 13 Medium, 오른쪽 `⌄` 14.
class AppDropdownChip extends StatelessWidget {
  const AppDropdownChip({super.key, required this.label, required this.onTap});

  /// 지금 고른 값. 예: `모든 단어팩`, `전체 기간`.
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surfaceSubtle,
        borderRadius: AppRadius.all(AppRadius.r4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.only(left: AppSpacing.s12, right: AppSpacing.s8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.s10,
              children: [
                Text(label, style: AppText.body13.medium.copyWith(height: 1, letterSpacing: 0)),
                const AppIcon(AppIcons.chevronDown, size: 14, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `App/Cards/Dashboard/Hero` — 홈 맨 위 인사 카드.
///
/// 그라데이션 03 · 반경 8 · 안쪽 18. 인사말(Title 22 ExtraBold), 아래 `학습하기 >`(기본문자 배경)와
/// `대결하기`(흰색 60%) 버튼, 높이 40 · 간격 8.
class AppDashboardHero extends StatelessWidget {
  const AppDashboardHero({
    super.key,
    required this.title,
    required this.onStudy,
    required this.onBattle,
    this.studyLabel = '학습하기',
    this.battleLabel = '대결하기',
  });

  /// 예: `한국님, 오늘도\n단어 10개만 해볼까요?`.
  final String title;

  final VoidCallback onStudy;
  final VoidCallback onBattle;
  final String studyLabel;
  final String battleLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s18),
      decoration: BoxDecoration(gradient: AppGradients.hero, borderRadius: AppRadius.all(AppRadius.r8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.title22),
          Gap.h(AppSpacing.s20),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: _HeroButton(label: studyLabel, dark: true, onTap: onStudy),
              ),
              Expanded(
                child: _HeroButton(label: battleLabel, dark: false, onTap: onBattle),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.label, required this.dark, required this.onTap});

  final String label;
  final bool dark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? Palette.gray01 : AppColors.textPrimary;
    return Semantics(
      button: true,
      child: Material(
        color: dark ? AppColors.textPrimary : PaletteAlpha.gray01A60,
        borderRadius: AppRadius.all(AppRadius.r4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s4,
              children: [
                Text(label, style: AppText.body13.bold.copyWith(color: fg, letterSpacing: 0)),
                if (dark) AppIcon(AppIcons.chevronRight, size: 16, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
