import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'social_models.dart';

enum FriendTab { friends, received, sent, blocked }

/// 친구 화면 동작들.
class FriendsActions {
  const FriendsActions({
    required this.onBack,
    required this.onSearch,
    required this.onOpenProfile,
    required this.onManage,
    required this.onAccept,
    required this.onDecline,
    required this.onCancel,
    required this.onUnblock,
    required this.onRequest,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onSearch;
  final ValueChanged<FriendUser> onOpenProfile;
  final ValueChanged<FriendUser> onManage;
  final ValueChanged<FriendUser> onAccept;
  final ValueChanged<FriendUser> onDecline;
  final ValueChanged<FriendUser> onCancel;
  final ValueChanged<FriendUser> onUnblock;
  final ValueChanged<FriendUser> onRequest;
}

/// Figma App-학생 `친구` · `받은요청` · `보낸요청` · `차단`.
///
/// 친구 찾기(이름·학번) · 탭(친구·받은 요청·보낸 요청·차단) · 탭별 줄과 버튼.
/// 검색어가 있으면 탭 대신 [searchResults]를 보여 준다.
class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key, required this.state, required this.actions, this.searchResults, this.onRetry});

  final ViewState<FriendsData> state;
  final ViewState<List<FriendSearchResult>>? searchResults;
  final FriendsActions actions;
  final VoidCallback? onRetry;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  FriendTab _tab = FriendTab.friends;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.actions;
    final d = widget.state.dataOrNull;
    final searching = _search.text.trim().isNotEmpty && widget.searchResults != null;
    return Scaffold(
      appBar: AppTopBar.back(title: '친구', onBack: a.onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
        children: [
          AppFriendSearchCard(
            controller: _search,
            helperText: '같은 학교 학생만 찾을 수 있어요.\n상대가 수락하면 친구 랭킹에서 함께 보여요.',
            onChanged: (_) => setState(() {}),
            onSubmitted: (q) => a.onSearch(q.trim()),
          ),
          Gap.h(AppSpacing.s20),
          if (searching)
            ViewStateBuilder<List<FriendSearchResult>>(
              state: widget.searchResults!,
              isEmpty: (l) => l.isEmpty,
              empty: const AppEmptyView(title: '찾는 학생이 없어요'),
              builder: (context, list) => _Group(children: [for (final r in list) _searchRow(r)]),
            )
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: IntrinsicWidth(
                child: AppSegmentedTab(
                  labels: [
                    '친구 ${d?.friends.length ?? ''}'.trim(),
                    '받은 요청 ${d?.received.length ?? ''}'.trim(),
                    '보낸 요청 ${d?.sent.length ?? ''}'.trim(),
                    '차단 ${d?.blocked.length ?? ''}'.trim(),
                  ],
                  selectedIndex: _tab.index,
                  onChanged: (i) => setState(() => _tab = FriendTab.values[i]),
                ),
              ),
            ),
            Gap.h(AppSpacing.s12),
            ViewStateBuilder<FriendsData>(
              state: widget.state,
              onRetry: widget.onRetry,
              isEmpty: (d) => _list(d).isEmpty,
              empty: AppEmptyView(icon: AppIcons.participant, title: _emptyTitle),
              builder: (context, d) => _Group(children: [for (final u in _list(d)) _row(u)]),
            ),
          ],
        ],
      ),
    );
  }

  String get _emptyTitle => switch (_tab) {
        FriendTab.friends => '아직 친구가 없어요',
        FriendTab.received => '받은 친구 요청이 없어요',
        FriendTab.sent => '보낸 친구 요청이 없어요',
        FriendTab.blocked => '차단한 사용자가 없어요',
      };

  List<FriendUser> _list(FriendsData d) => switch (_tab) {
        FriendTab.friends => d.friends,
        FriendTab.received => d.received,
        FriendTab.sent => d.sent,
        FriendTab.blocked => d.blocked,
      };

  Widget _row(FriendUser u) {
    final a = widget.actions;
    return switch (_tab) {
      FriendTab.friends => AppFriendRow.friend(name: u.name, subtitle: u.subtitle, onManage: () => a.onManage(u), onTap: () => a.onOpenProfile(u)),
      FriendTab.received => AppFriendRow.received(name: u.name, subtitle: u.subtitle, onAccept: () => a.onAccept(u), onDecline: () => a.onDecline(u)),
      FriendTab.sent => AppFriendRow.sent(name: u.name, subtitle: u.subtitle, onCancel: () => a.onCancel(u)),
      FriendTab.blocked => AppFriendRow.blocked(name: u.name, subtitle: u.subtitle, onUnblock: () => a.onUnblock(u)),
    };
  }

  Widget _searchRow(FriendSearchResult r) {
    final a = widget.actions;
    final u = r.user;
    return switch (r.relation) {
      FriendRelation.friend => AppFriendRow.friend(name: u.name, subtitle: u.subtitle, onManage: () => a.onManage(u), onTap: () => a.onOpenProfile(u)),
      FriendRelation.received => AppFriendRow.received(name: u.name, subtitle: u.subtitle, onAccept: () => a.onAccept(u), onDecline: () => a.onDecline(u)),
      FriendRelation.sent => AppFriendRow.sent(name: u.name, subtitle: u.subtitle, onCancel: () => a.onCancel(u)),
      FriendRelation.blocked => AppFriendRow.blocked(name: u.name, subtitle: u.subtitle, onUnblock: () => a.onUnblock(u)),
      FriendRelation.none => AppFriendRow(
          name: u.name,
          subtitle: u.subtitle,
          onTap: () => a.onOpenProfile(u),
          actions: [
            AppChipButton(label: '친구 요청', icon: AppIcons.plus, variant: AppChipButtonVariant.primary, size: AppChipButtonSize.medium, onPressed: () => a.onRequest(u)),
          ],
        ),
    };
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppRadius.all(AppRadius.r8)),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Figma App-학생 `프로필 조회` · `차단 후`.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onFriendAction,
    required this.onBlock,
    required this.onUnblock,
    required this.onReport,
    this.onRetry,
  });

  final ViewState<UserProfile> state;
  final VoidCallback onBack;

  /// 관계에 따라 친구 관리·요청·수락·취소.
  final ValueChanged<UserProfile> onFriendAction;
  final ValueChanged<UserProfile> onBlock;
  final ValueChanged<UserProfile> onUnblock;
  final ValueChanged<UserProfile> onReport;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '프로필', onBack: onBack),
      body: ViewStateBuilder<UserProfile>(
        state: state,
        onRetry: onRetry,
        builder: (context, p) {
          final blocked = p.relation == FriendRelation.blocked;
          final friendLabel = switch (p.relation) {
            FriendRelation.friend => '친구',
            FriendRelation.sent => '요청 취소',
            FriendRelation.received => '수락',
            _ => '친구 요청',
          };
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              AppProfileCard(
                name: p.name,
                subtitle: p.subtitle,
                relation: p.relation == FriendRelation.friend ? '친구' : null,
                badge: blocked || p.representativeBadge == null
                    ? null
                    : AppTag(p.representativeBadge!.title, leading: AppMedalIcon(p.representativeBadge!.medal, size: 12)),
                actions: blocked
                    ? [
                        AppChipButton(label: '차단 해제', size: AppChipButtonSize.large, onPressed: () => onUnblock(p)),
                        AppChipButton(label: '신고', variant: AppChipButtonVariant.plain, size: AppChipButtonSize.large, onPressed: () => onReport(p)),
                      ]
                    : [
                        AppChipButton(
                          label: friendLabel,
                          icon: p.relation == FriendRelation.friend ? AppIcons.check : null,
                          variant: p.relation == FriendRelation.none || p.relation == FriendRelation.received
                              ? AppChipButtonVariant.primary
                              : AppChipButtonVariant.filled,
                          size: AppChipButtonSize.large,
                          onPressed: () => onFriendAction(p),
                        ),
                        AppChipButton(label: '차단', size: AppChipButtonSize.large, onPressed: () => onBlock(p)),
                        AppChipButton(label: '신고', variant: AppChipButtonVariant.plain, size: AppChipButtonSize.large, onPressed: () => onReport(p)),
                      ],
                achievements: blocked
                    ? const []
                    : [for (final t in p.achievements) AppAchievementChip(icon: const AppIcon(AppIcons.medal, size: 14), label: t)],
                weeklyStats: blocked || p.schoolRank == null
                    ? const []
                    : [
                        AppStatItem(label: '학교 순위', value: '${p.schoolRank}', unit: '위'),
                        AppStatItem(label: '이번 주 XP', value: formatThousands(p.weeklyXp ?? 0)),
                      ],
              ),
              if (blocked) ...[
                Gap.h(AppSpacing.s40),
                Text('차단한 사용자예요.\n차단을 풀면 프로필과 업적을 다시 볼 수 있어요.',
                    textAlign: TextAlign.center, style: AppText.body13.copyWith(color: AppColors.textSecondary)),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Figma App-학생 `차단 바텀시트`. 차단하면 true.
Future<bool> showBlockSheet(BuildContext context, {required String name}) => showAppConfirmSheet(
      context,
      title: '$name님을 차단할까요?',
      message: '친구와 친구 요청이 모두 끊기고,\n상대는 나에게 친구 요청·리액션을 보낼 수 없어요.\n상대에게 알림은 가지 않아요.',
      confirmLabel: '차단',
      cancelLabel: '취소',
      destructive: true,
    );

/// 친구 끊기 확인. 끊으면 true.
Future<bool> showUnfriendSheet(BuildContext context, {required String name}) => showAppConfirmSheet(
      context,
      title: '$name님과 친구를 끊을까요?',
      message: '친구 랭킹에서 서로 보이지 않아요. 상대에게 알림은 가지 않아요.',
      confirmLabel: '친구 끊기',
      cancelLabel: '취소',
      destructive: true,
    );
