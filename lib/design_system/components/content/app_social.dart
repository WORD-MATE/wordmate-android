import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_chip_button.dart';
import '../controls/app_text_field.dart';
import 'app_card.dart';
import 'app_rewards.dart';
import 'app_ranking.dart';
import 'app_stats.dart';

/// Figma `App/Social/Friend-row/Friend|Received|Sent|Blocked` — 친구 목록 한 줄.
///
/// 위아래 12 · 간격 12 · 아래 테두리. 아바타 36, 이름(Body 14 Bold), 설명(Caption 12, 흐린문자),
/// 오른쪽 [actions]에는 [AppChipButton] (`medium`)을 넣는다. 상태별 버튼은 이름 붙은 생성자로 만든다.
class AppFriendRow extends StatelessWidget {
  const AppFriendRow({super.key, required this.name, this.subtitle, this.actions = const [], this.onTap});

  /// 친구 — `✓ 친구`.
  AppFriendRow.friend({Key? key, required String name, String? subtitle, required VoidCallback onManage, VoidCallback? onTap})
      : this(
          key: key,
          name: name,
          subtitle: subtitle,
          onTap: onTap,
          actions: [
            AppChipButton(label: '친구', icon: AppIcons.check, size: AppChipButtonSize.medium, onPressed: onManage),
          ],
        );

  /// 받은 요청 — `수락` · `거절`.
  AppFriendRow.received({
    Key? key,
    required String name,
    String? subtitle,
    required VoidCallback onAccept,
    required VoidCallback onDecline,
  }) : this(
          key: key,
          name: name,
          subtitle: subtitle,
          actions: [
            AppChipButton(label: '수락', variant: AppChipButtonVariant.primary, size: AppChipButtonSize.medium, onPressed: onAccept),
            AppChipButton(label: '거절', size: AppChipButtonSize.medium, onPressed: onDecline),
          ],
        );

  /// 보낸 요청 — `요청 취소`.
  AppFriendRow.sent({Key? key, required String name, String? subtitle, required VoidCallback onCancel})
      : this(
          key: key,
          name: name,
          subtitle: subtitle,
          actions: [AppChipButton(label: '요청 취소', size: AppChipButtonSize.medium, onPressed: onCancel)],
        );

  /// 차단한 사용자 — `차단 해제`.
  AppFriendRow.blocked({Key? key, required String name, String? subtitle, required VoidCallback onUnblock})
      : this(
          key: key,
          name: name,
          subtitle: subtitle,
          actions: [AppChipButton(label: '차단 해제', size: AppChipButtonSize.medium, onPressed: onUnblock)],
        );

  final String name;

  /// 예: `2학년 2반 · Lv.23 골드`, `2학년 2반 · 2시간 전 요청`.
  final String? subtitle;

  final List<Widget> actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            const AppAvatar(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (subtitle != null)
                    Text(subtitle!, style: AppText.caption12.copyWith(color: AppColors.textTertiary), maxLines: 1),
                ],
              ),
            ),
            if (actions.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, spacing: AppSpacing.s6, children: actions),
          ],
        ),
      ),
    );
  }
}

/// Figma `App/Social/Friend-search` — 친구 찾기 카드.
///
/// 카드배경 · 안쪽 20. 제목(Body 15 Bold) · 검색창 · 안내(Caption 12, 흐린문자).
class AppFriendSearchCard extends StatelessWidget {
  const AppFriendSearchCard({
    super.key,
    this.controller,
    this.onSubmitted,
    this.onChanged,
    this.title = '친구 찾기',
    this.hintText = '이름 또는 학번 (예: 2201)',
    this.helperText,
  });

  final String title;
  final String hintText;
  final String? helperText;
  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Semantics(header: true, child: Text(title, style: AppText.body15.bold)),
          AppTextField(
            controller: controller,
            hintText: hintText,
            leadingIcon: AppIcons.search,
            textInputAction: TextInputAction.search,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
          if (helperText != null) Text(helperText!, style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
        ],
      ),
    );
  }
}

/// Figma `App/Social/Profile` — 다른 학생의 프로필.
///
/// 머리 카드(아바타 56 · 이름 Title 20 + 관계 꼬리표 · 소속 · 대표 배지 · 동작 버튼),
/// `업적 N` 꼬리표 묶음, `이번 주 랭킹` 지표 카드를 간격 12로 쌓는다.
class AppProfileCard extends StatelessWidget {
  const AppProfileCard({
    super.key,
    required this.name,
    this.subtitle,
    this.relation,
    this.badge,
    this.actions = const [],
    this.achievements = const [],
    this.weeklyStats = const [],
  });

  final String name;

  /// 예: `1학년 3반 · Lv.23 골드`.
  final String? subtitle;

  /// 예: `친구`.
  final String? relation;

  /// 대표 배지. 예: `AppTag('9월 월간 금', leading: AppMedalIcon(AppMedal.gold))`.
  final Widget? badge;

  /// 보통 `✓ 친구` · `차단` · `신고`([AppChipButton]).
  final List<Widget> actions;

  final List<AppAchievementChip> achievements;

  /// `이번 주 랭킹` 지표. 비어 있으면 카드를 그리지 않는다.
  final List<AppStatItem> weeklyStats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s16,
            children: [
              Row(
                spacing: AppSpacing.s16,
                children: [
                  const AppAvatar(size: 56),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s4,
                      children: [
                        Row(
                          spacing: AppSpacing.s6,
                          children: [
                            Flexible(
                              child: Semantics(
                                header: true,
                                child: Text(name, style: AppText.title20.extraBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ),
                            ),
                            if (relation != null) AppTag(relation!),
                          ],
                        ),
                        if (subtitle != null) Text(subtitle!, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
                        ?badge,
                      ],
                    ),
                  ),
                ],
              ),
              if (actions.isNotEmpty) Row(spacing: AppSpacing.s8, children: actions),
            ],
          ),
        ),
        if (achievements.isNotEmpty) ...[
          Text('업적 ${achievements.length}', style: AppText.caption12.semiBold.copyWith(color: AppColors.textSecondary)),
          AppCard(child: Wrap(spacing: AppSpacing.s6, runSpacing: AppSpacing.s6, children: achievements)),
        ],
        if (weeklyStats.isNotEmpty)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                Semantics(header: true, child: Text('이번 주 랭킹', style: AppText.body15.bold)),
                AppStatGroup(items: weeklyStats, card: false),
              ],
            ),
          ),
      ],
    );
  }
}
