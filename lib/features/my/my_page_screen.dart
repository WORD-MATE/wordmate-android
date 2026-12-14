import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/menu_list.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'my_models.dart';

/// 마이페이지 메뉴 묶음.
enum MyMenu { study, activity, settings, account, support }

/// 마이페이지 동작들.
class MyPageActions {
  const MyPageActions({
    required this.onEditProfile,
    required this.onXpHistory,
    required this.onBadges,
    required this.onMenu,
    required this.onNotifications,
  });

  final VoidCallback onEditProfile;
  final VoidCallback onXpHistory;
  final VoidCallback onBadges;
  final ValueChanged<MyMenu> onMenu;
  final VoidCallback onNotifications;
}

/// Figma App-학생 `마이페이지`.
///
/// 프로필(아바타 편집·대표 배지) · 레벨과 XP · 연속 학습·주간 순위·대결 승리 · 랭킹 배지 · 메뉴 다섯 묶음.
class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key, required this.state, required this.actions, this.hasUnreadNotifications = false, this.onRetry});

  final ViewState<MyPageData> state;
  final MyPageActions actions;
  final bool hasUnreadNotifications;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final a = actions;
    return Scaffold(
      appBar: AppTopBar.title(title: '마이페이지', actions: [
        AppIconButton(icon: AppIcons.notification, tooltip: '알림', showDot: hasUnreadNotifications, onPressed: a.onNotifications),
      ]),
      body: ViewStateBuilder<MyPageData>(
        state: state,
        onRetry: onRetry,
        builder: (context, d) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s32),
          children: [
            _ProfileCard(data: d, onEdit: a.onEditProfile, onXpHistory: a.onXpHistory),
            Gap.h(AppSpacing.s20),
            AppSectionHeader(title: '랭킹 배지 ${d.badgeTotal}', actionLabel: '전체 보기', onAction: a.onBadges),
            Gap.h(AppSpacing.s8),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (d.badgeTotal == 0)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.s8),
                      child: Text('주간·월간 랭킹 상위 10%에 들면 배지를 받아요.',
                          style: AppText.caption12.copyWith(color: AppColors.textTertiary)),
                    )
                  else ...[
                    Padding(padding: const EdgeInsets.all(AppSpacing.s4), child: AppBadgeCounts(counts: d.badgeCounts)),
                    for (final b in d.recentBadges)
                      AppBadgeItem(medal: b.medal, title: b.title, subtitle: b.subtitle, representative: b.representative, onTap: a.onBadges),
                  ],
                ],
              ),
            ),
            Gap.h(AppSpacing.s20),
            MenuGroup(children: [
              MenuRow(icon: AppIcons.history, title: '학습', value: '학습 기록 · 오답노트 · 오늘의 문장', onTap: () => a.onMenu(MyMenu.study)),
              MenuRow(icon: AppIcons.starFilled, title: '활동', value: '친구 · 업적 · XP 내역', onTap: () => a.onMenu(MyMenu.activity)),
              MenuRow(icon: AppIcons.appearance, title: '설정', value: '화면 · 알림 · 소리', onTap: () => a.onMenu(MyMenu.settings)),
              MenuRow(icon: AppIcons.profile, title: '계정', value: '로그인 기기 · 로그아웃', onTap: () => a.onMenu(MyMenu.account)),
              MenuRow(icon: AppIcons.support, title: '고객센터', value: '공지 · FAQ · 약관', onTap: () => a.onMenu(MyMenu.support)),
            ]),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.data, required this.onEdit, required this.onXpHistory});

  final MyPageData data;
  final VoidCallback onEdit;
  final VoidCallback onXpHistory;

  @override
  Widget build(BuildContext context) {
    final d = data;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: AppSpacing.s14,
            children: [
              Semantics(
                button: true,
                label: '프로필 사진 바꾸기',
                child: GestureDetector(
                  onTap: onEdit,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const AppAvatar(size: 56),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: AppColors.textPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.surface, width: 2),
                          ),
                          child: const AppIcon(AppIcons.editProfile, size: 10, color: Palette.gray01),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Text(d.name, style: AppText.title20),
                    Text(d.affiliation, style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
                    if (d.representativeBadge != null)
                      AppTag(
                        d.representativeBadge!.title,
                        leading: AppMedalIcon(d.representativeBadge!.medal, size: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Gap.h(AppSpacing.s20),
          Row(
            spacing: AppSpacing.s6,
            children: [
              Text('Lv.${d.level}', style: AppText.title17.extraBold),
              AppTag(d.tierName),
              const Spacer(),
              AppChipButton(label: 'XP 내역', icon: AppIcons.chevronRight, variant: AppChipButtonVariant.plain, onPressed: onXpHistory),
            ],
          ),
          Gap.h(AppSpacing.s8),
          AppProgressBar(value: d.levelProgress),
          Gap.h(AppSpacing.s6),
          Row(
            children: [
              Text('누적 ${formatThousands(d.totalXp)} XP', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              const Spacer(),
              Text('다음 ${d.nextTierName}까지 ${formatThousands(d.xpToNextTier)} XP',
                  style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            ],
          ),
          Gap.h(AppSpacing.s16),
          Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(child: _MiniStat(label: '연속 학습', value: '${d.streakDays}', unit: '일')),
              Expanded(child: _MiniStat(label: '이번 주 순위', value: d.weeklyRank == null ? '-' : '${d.weeklyRank}', unit: '위')),
              Expanded(child: _MiniStat(label: '대결 승리', value: '${d.battleWins}', unit: '회')),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.unit});

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s10),
      decoration: BoxDecoration(color: AppColors.background, borderRadius: AppRadius.all(AppRadius.r6)),
      child: AppStatItem(label: label, value: value, unit: unit),
    );
  }
}

/// Figma App-학생 `학습` · `활동` · `설정`(진입) · `계정` · `고객센터` — 마이페이지 메뉴 묶음 화면.
class MyMenuScreen extends StatelessWidget {
  const MyMenuScreen({super.key, required this.title, required this.onBack, required this.rows});

  final String title;
  final VoidCallback onBack;
  final List<MenuRow> rows;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: title, onBack: onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
        children: [MenuGroup(children: rows)],
      ),
    );
  }
}
