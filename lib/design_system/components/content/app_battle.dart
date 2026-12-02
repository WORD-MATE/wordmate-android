import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';
import '../controls/app_chip_button.dart';
import 'app_card.dart';
import 'app_ranking.dart';
import 'app_stats.dart';

/// Figma `App/Battle/Participant`, `App/Battle/Empty-seat` — 대기실의 자리 하나.
///
/// 보조배경 · 반경 8 · 위아래 16. 아바타 40, 이름(Body 14 Bold, 나는 `(나)`를 흐린문자로),
/// 소속(Caption 11). [name]이 null이면 빈자리 — 흐린 아바타와 `기다리는 중`.
class AppBattleSeat extends StatelessWidget {
  const AppBattleSeat({
    super.key,
    this.name,
    this.subtitle,
    this.isMe = false,
    this.isHost = false,
    this.onKick,
    this.emptyLabel = '기다리는 중',
  });

  /// null이면 빈자리.
  final String? name;
  final String? subtitle;
  final bool isMe;

  /// 왼쪽 위에 `방장` 꼬리표.
  final bool isHost;

  /// 방장이 볼 때 오른쪽 위 내보내기(×) 버튼.
  final VoidCallback? onKick;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final seat = _seat();
    if (!isHost && onKick == null) return seat;
    return Stack(
      children: [
        seat,
        if (isHost)
          const Positioned(
            top: AppSpacing.s8,
            left: AppSpacing.s8,
            child: AppTag('방장', background: AppColors.primary, foreground: AppColors.onPrimary),
          ),
        if (onKick != null)
          Positioned(
            top: 0,
            right: 0,
            child: AppIconButton(
              icon: AppIcons.removeParticipant,
              tooltip: '$name 내보내기',
              color: AppColors.textSecondary,
              onPressed: onKick,
            ),
          ),
      ],
    );
  }

  Widget _seat() {
    final empty = name == null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s16),
      decoration: BoxDecoration(color: empty ? AppColors.surface : AppColors.surfaceDisabled, borderRadius: AppRadius.all(AppRadius.r8)),
      child: MergeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            Opacity(opacity: empty ? 0.5 : 1, child: const AppAvatar(size: 40)),
            if (empty)
              Text(emptyLabel, style: AppText.caption11.copyWith(color: AppColors.textTertiary))
            else
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: name, style: AppText.body14.bold),
                        if (isMe)
                          TextSpan(
                            text: ' (나)',
                            style: AppText.body14.medium.copyWith(color: AppColors.textTertiary),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) Text(subtitle!, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Battle/Pack-option` (+ `-selected`) — 대결에 쓸 단어팩 고르기.
///
/// 카드배경(선택 시 비활성배경) · 반경 8 · 안쪽 16. 제목 Body 15 Bold, 설명 Caption 12(흐린문자),
/// 오른쪽에 빈 원(테두리 1.5) 또는 대표색 체크.
class AppPackOption extends StatelessWidget {
  const AppPackOption({super.key, required this.title, required this.selected, required this.onTap, this.subtitle});

  final String title;

  /// 예: `내 단어팩 · 18단어`.
  final String? subtitle;

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.surfaceDisabled : AppColors.surface,
        borderRadius: AppRadius.all(AppRadius.r8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s2,
                    children: [
                      Text(title, style: AppText.body15.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                      if (subtitle != null) Text(subtitle!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                    ],
                  ),
                ),
                _CheckMark(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 선택 표시 — 지름 20, 꺼짐은 입력테두리 원, 켜짐은 대표색 원과 체크.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? Palette.lime02 : null,
        border: selected ? null : Border.all(color: AppColors.borderInput, width: 1.5),
      ),
      child: selected ? const AppIcon(AppIcons.check, size: 12, color: Palette.gray01) : null,
    );
  }
}

/// Figma `App/Battle/Invite-panel` — 대결방 초대 코드와 방 설정.
///
/// 카드배경 · 반경 8 · 안쪽 16. 코드 숫자 칸(비활성배경, 반경 6, 높이 48, Title 22),
/// `코드 복사` · `링크 공유`, 아래 이름(Caption 11)과 값(Body 14 Bold) 목록.
class AppInvitePanel extends StatelessWidget {
  const AppInvitePanel({
    super.key,
    required this.code,
    required this.onCopy,
    required this.onShare,
    this.details = const [],
    this.label = '초대 코드',
  });

  final String label;

  /// 보통 숫자 6자리.
  final String code;

  final VoidCallback onCopy;
  final VoidCallback onShare;

  /// 예: `('단어팩', '수능 필수 영단어 Day 12')`.
  final List<(String, String)> details;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
          Gap.h(AppSpacing.s8),
          Semantics(
            label: '$label ${code.split('').join(' ')}',
            excludeSemantics: true,
            child: Row(
              spacing: AppSpacing.s6,
              children: [
                for (final digit in code.split(''))
                  Expanded(
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: AppColors.surfaceDisabled, borderRadius: AppRadius.all(AppRadius.r6)),
                      child: Text(digit, style: AppText.title22),
                    ),
                  ),
              ],
            ),
          ),
          Gap.h(AppSpacing.s12),
          Row(
            spacing: AppSpacing.s8,
            children: [
              AppChipButton(label: '코드 복사', icon: AppIcons.copy, size: AppChipButtonSize.large, onPressed: onCopy),
              AppChipButton(label: '링크 공유', icon: AppIcons.linkShare, size: AppChipButtonSize.large, onPressed: onShare),
            ],
          ),
          for (final (name, value) in details) ...[
            Gap.h(AppSpacing.s14),
            MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  Text(value, style: AppText.body14.bold),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Figma `App/Battle/Question-section` 위쪽 — 대결 중 내 순위와 점수 줄.
///
/// 카드배경 · 반경 6 · 높이 40 · 좌우 12. `현재 5위`(Body 13, 순위 Bold) · 점수(Body 13 Bold).
class AppBattleStatusBar extends StatelessWidget {
  const AppBattleStatusBar({super.key, required this.rank, required this.score});

  final int rank;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.all(AppRadius.r6)),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '현재 ', style: AppText.body13.medium),
                  TextSpan(text: '$rank위', style: AppText.body13.extraBold),
                ],
              ),
            ),
          ),
          Text('${formatThousands(score)}점', style: AppText.body13.bold),
        ],
      ),
    );
  }
}

/// Figma `App/Battle/Question-section` 아래쪽 — 상대에게 보내는 이모지 반응.
///
/// 이모지 22 · 칸 40×40 · 가운데 정렬.
class AppReactionBar extends StatelessWidget {
  const AppReactionBar({super.key, required this.onReact, this.reactions = defaultReactions});

  static const defaultReactions = ['👍', '🔥', '👏', '😂', '😮', '😢'];

  final List<String> reactions;
  final ValueChanged<String> onReact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final emoji in reactions)
          Semantics(
            button: true,
            label: '$emoji 반응 보내기',
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => onReact(emoji),
              radius: 20,
              child: SizedBox.square(
                dimension: 40,
                child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22, height: 1))),
              ),
            ),
          ),
      ],
    );
  }
}

/// Figma `App/Battle/Live-rank-row` — 대결 중 실시간 순위 한 줄.
///
/// 순위(Body 13 Bold) · 아바타 24 · 이름(Body 13 SemiBold) · 방금 얻은 점수(Caption 11, 흐린문자) · 점수(Body 14 ExtraBold).
class AppLiveRankRow extends StatelessWidget {
  const AppLiveRankRow({super.key, required this.rank, required this.name, required this.score, this.gained, this.isMe = false});

  final int rank;
  final String name;
  final int score;

  /// 직전 문항에서 얻은 점수. 예: `113` → `+113`.
  final int? gained;

  final bool isMe;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      decoration: BoxDecoration(color: isMe ? PaletteAlpha.lime02A18 : null, borderRadius: AppRadius.all(AppRadius.r4)),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          SizedBox(width: 16, child: Text('$rank', style: AppText.body13.bold)),
          const AppAvatar(size: 24),
          Expanded(
            child: Text(name, style: AppText.body13.semiBold, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          if (gained != null) Text('+$gained', style: AppText.caption11.semiBold.copyWith(color: AppColors.textTertiary)),
          Text(formatThousands(score), style: AppText.body14.extraBold),
        ],
      ),
    );
  }
}

/// Figma `App/Battle/Result-row` — 대결 결과의 전체 순위 한 줄.
///
/// 높이 40 · 반경 4 · 좌우 12. 나는 비활성배경. 이름(Body 13 Bold) 뒤에 `· 9개 정답`(Caption 11),
/// 점수(Body 14 ExtraBold), [onReport]가 있으면 `신고`(Caption 11, 흐린문자).
class AppBattleResultRow extends StatelessWidget {
  const AppBattleResultRow({
    super.key,
    required this.rank,
    required this.name,
    required this.correctCount,
    required this.score,
    this.isMe = false,
    this.onReport,
  });

  final int rank;
  final String name;
  final int correctCount;
  final int score;
  final bool isMe;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.only(left: AppSpacing.s12, right: AppSpacing.s4),
      decoration: BoxDecoration(color: isMe ? AppColors.surfaceDisabled : null, borderRadius: AppRadius.all(AppRadius.r4)),
      child: Row(
        spacing: AppSpacing.s8,
        children: [
          SizedBox(width: 16, child: Text('$rank', style: AppText.body13.bold)),
          const AppAvatar(size: 24),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: name, style: AppText.body13.bold),
                  TextSpan(
                    text: ' · $correctCount개 정답',
                    style: AppText.caption11.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(formatThousands(score), style: AppText.body14.extraBold),
          SizedBox(
            width: 36,
            child: onReport == null
                ? null
                : TextButton(
                    onPressed: onReport,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(36, 32),
                      foregroundColor: AppColors.textTertiary,
                      textStyle: AppText.caption11,
                    ),
                    child: Text('신고', semanticsLabel: '$name 신고'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Figma `App/Battle/Mode-card/Quick|Create` — 대결 방식 카드.
///
/// 반경 8 · 안쪽 16 · 간격 12. 아이콘 칸 32(반경 6), 제목 Body 15 Bold, 설명 Caption 12, 오른쪽 `>`.
/// [highlighted]면 대표색 바탕(`빠른 대결`), 아니면 카드배경.
class AppModeCard extends StatelessWidget {
  const AppModeCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlighted = false,
  });

  final AppIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final sub = highlighted ? PaletteAlpha.gray18A65 : AppColors.textTertiary;
    return Material(
      color: highlighted ? AppColors.primary : AppColors.surface,
      borderRadius: AppRadius.all(AppRadius.r8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: highlighted ? PaletteAlpha.gray18A8 : AppColors.background,
                  borderRadius: AppRadius.all(AppRadius.r6),
                ),
                child: AppIcon(icon, size: 18, color: AppColors.textPrimary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.body15.bold.copyWith(color: AppColors.onPrimary)),
                    Text(subtitle, style: AppText.caption12.copyWith(color: sub), maxLines: 2),
                  ],
                ),
              ),
              AppIcon(AppIcons.chevronRight, size: 16, color: sub),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma `App/Battle/Lobby`의 대결 기록 한 줄.
///
/// 순위 칸 32(반경 6, 1위는 대표색) · 단어팩 이름(Body 14 Bold) · 날짜와 인원(Caption 11) · 점수(Body 14 ExtraBold) · `>`.
class AppBattleHistoryRow extends StatelessWidget {
  const AppBattleHistoryRow({
    super.key,
    required this.rankLabel,
    required this.title,
    required this.subtitle,
    required this.score,
    this.highlight = false,
    this.onTap,
  });

  /// 예: `1위`, `이탈`.
  final String rankLabel;
  final String title;

  /// 예: `11.07 · 4명 중`.
  final String subtitle;

  final int score;

  /// 1위처럼 강조할 때 대표색 순위 칸.
  final bool highlight;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: highlight ? AppColors.primary : AppColors.surfaceDisabled,
                borderRadius: AppRadius.all(AppRadius.r6),
              ),
              child: Text(rankLabel, style: AppText.caption11.extraBold.copyWith(height: 1)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(subtitle, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                ],
              ),
            ),
            Text('${formatThousands(score)}점', style: AppText.body14.extraBold),
            if (onTap != null) const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.textTertiary),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Battle/Lobby` 위쪽 — `내 대결 기록` 카드: 지표 세 칸과 최근 기록 목록.
class AppBattleRecordCard extends StatelessWidget {
  const AppBattleRecordCard({super.key, required this.stats, this.history = const [], this.title = '내 대결 기록'});

  final String title;
  final List<AppStatItem> stats;
  final List<AppBattleHistoryRow> history;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: AppText.body15.bold)),
          Gap.h(AppSpacing.s12),
          AppStatGroup(items: stats, card: false),
          if (history.isNotEmpty) ...[
            Gap.h(AppSpacing.s14),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            Gap.h(AppSpacing.s4),
            ...history,
          ],
        ],
      ),
    );
  }
}
