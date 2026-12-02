import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'home_models.dart';

/// Figma App-학생 `알림` — 제목 옆 안 읽은 수, `모두 읽음`, 설정, 알림 목록.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onOpen,
    required this.onReadAll,
    required this.onSettings,
    this.onRetry,
    this.onLoadMore,
  });

  final ViewState<List<NotificationEntry>> state;
  final VoidCallback onBack;
  final ValueChanged<NotificationEntry> onOpen;
  final VoidCallback onReadAll;
  final VoidCallback onSettings;
  final VoidCallback? onRetry;

  /// 목록 끝에 닿으면 다음 페이지를 부른다 (cursor 페이지네이션).
  final VoidCallback? onLoadMore;

  @override
  Widget build(BuildContext context) {
    final unread = state.dataOrNull?.where((n) => !n.read).length ?? 0;
    return Scaffold(
      appBar: AppTopBar.back(
        title: '알림',
        onBack: onBack,
        actions: [
          if (unread > 0)
            AppChipButton(label: '모두 읽음', variant: AppChipButtonVariant.plain, onPressed: onReadAll),
          AppIconButton(icon: AppIcons.appearance, tooltip: '알림 설정', onPressed: onSettings),
        ],
      ),
      body: ViewStateBuilder<List<NotificationEntry>>(
        state: state,
        onRetry: onRetry,
        isEmpty: (list) => list.isEmpty,
        empty: const AppEmptyView(icon: AppIcons.notificationEmpty, title: '새 알림이 없어요'),
        builder: (context, list) => NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (onLoadMore != null && n.metrics.extentAfter < 200) onLoadMore!();
            return false;
          },
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(indent: AppSpacing.s20, endIndent: AppSpacing.s20),
            itemBuilder: (context, i) => NotificationTile(entry: list[i], onTap: () => onOpen(list[i])),
          ),
        ),
      ),
    );
  }
}

/// 알림 한 줄 — 종류 아이콘 · 제목(안 읽으면 빨간 점) · 본문 한 줄 · 시간 · `읽음`.
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.entry, required this.onTap});

  final NotificationEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _iconFor(entry.kind);
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20, vertical: AppSpacing.s12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
                child: Padding(padding: const EdgeInsets.all(AppSpacing.s8), child: AppIcon(icon, size: 18, color: color)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s2,
                  children: [
                    Row(
                      spacing: AppSpacing.s4,
                      children: [
                        Flexible(child: Text(entry.title, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
                        if (!entry.read)
                          Semantics(
                            label: '안 읽음',
                            child: Container(
                              width: 5,
                              height: 5,
                              decoration: const BoxDecoration(color: AppColors.notification, shape: BoxShape.circle),
                            ),
                          ),
                      ],
                    ),
                    Text(entry.body,
                        style: AppText.caption12.copyWith(color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(entry.timeLabel, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
              if (entry.read) Text('읽음', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
            ],
          ),
        ),
      ),
    );
  }

  static (AppIconData, Color) _iconFor(NotificationKind kind) => switch (kind) {
        NotificationKind.battle => (AppIcons.lightning, AppColors.favorite),
        NotificationKind.morning => (AppIcons.sentence, AppColors.learning),
        NotificationKind.friend => (AppIcons.participant, AppColors.info),
        NotificationKind.ranking => (AppIcons.trophy, AppColors.favorite),
        NotificationKind.study => (AppIcons.vocabularyBook, AppColors.info),
        NotificationKind.notice => (AppIcons.notice, AppColors.textSecondary),
        NotificationKind.badge => (AppIcons.medal, AppColors.favorite),
        NotificationKind.support => (AppIcons.support, AppColors.textSecondary),
        NotificationKind.account => (AppIcons.devices, AppColors.error),
      };
}
