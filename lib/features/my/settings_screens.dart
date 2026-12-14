import 'package:flutter/material.dart';

import '../../common/view_state.dart';
import '../../common/widgets/menu_list.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'my_models.dart';

/// Figma App-학생 `설정` — 랭킹 공개, 화면 모드, 글자 크기, 알림 설정, 효과음, 진동, 앱 버전.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onChanged,
    required this.onNotificationSettings,
    this.onRetry,
  });

  final ViewState<AppSettings> state;
  final VoidCallback onBack;
  final ValueChanged<AppSettings> onChanged;
  final VoidCallback onNotificationSettings;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '설정', onBack: onBack),
      body: ViewStateBuilder<AppSettings>(
        state: state,
        onRetry: onRetry,
        builder: (context, s) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s8, AppSpacing.s20, AppSpacing.s24),
          children: [
            MenuGroup(children: [
              MenuRow(
                icon: AppIcons.rankingVisibility,
                title: '랭킹 공개',
                subtitle: '끄면 순위 목록에 나오지 않아요',
                trailing: AppSwitch(value: s.rankingPublic, semanticLabel: '랭킹 공개', onChanged: (v) => onChanged(s.copyWith(rankingPublic: v))),
              ),
              MenuRow(
                icon: AppIcons.appearance,
                title: '화면 모드',
                trailing: _Seg<ThemeSetting>(
                  values: ThemeSetting.values,
                  selected: s.theme,
                  label: (t) => t.label,
                  onChanged: (t) => onChanged(s.copyWith(theme: t)),
                ),
              ),
              MenuRow(
                icon: AppIcons.translate,
                title: '글자 크기',
                trailing: _Seg<FontSizeSetting>(
                  values: FontSizeSetting.values,
                  selected: s.fontSize,
                  label: (f) => f.label,
                  onChanged: (f) => onChanged(s.copyWith(fontSize: f)),
                ),
              ),
              MenuRow(icon: AppIcons.notification, title: '알림 설정', value: s.reminderLabel, onTap: onNotificationSettings),
              MenuRow(
                icon: AppIcons.volume,
                title: '효과음',
                subtitle: '대결 중 정답·오답 소리',
                trailing: AppSwitch(value: s.soundEffects, semanticLabel: '효과음', onChanged: (v) => onChanged(s.copyWith(soundEffects: v))),
              ),
              MenuRow(
                icon: AppIcons.mobile,
                title: '진동',
                subtitle: '대결 중 정답·오답 진동',
                trailing: AppSwitch(value: s.vibration, semanticLabel: '진동', onChanged: (v) => onChanged(s.copyWith(vibration: v))),
              ),
              MenuRow(
                icon: AppIcons.notice,
                title: '앱 버전',
                subtitle: '${s.appVersion} · ${s.latestVersion ? '최신 버전이에요' : '새 버전이 있어요'}',
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Seg<T> extends StatelessWidget {
  const _Seg({required this.values, required this.selected, required this.label, required this.onChanged});

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: AppSegmentedTab(
        labels: [for (final v in values) label(v)],
        selectedIndex: values.indexOf(selected),
        onChanged: (i) => onChanged(values[i]),
      ),
    );
  }
}

/// Figma App-학생 `알림 설정` — 받을 알림 스위치, 학습 리마인더 시간·요일.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onChanged,
    this.onRetry,
  });

  static const _days = ['월', '화', '수', '목', '금', '토', '일'];

  final ViewState<NotificationSettings> state;
  final VoidCallback onBack;
  final ValueChanged<NotificationSettings> onChanged;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '알림 설정', onBack: onBack),
      body: ViewStateBuilder<NotificationSettings>(
        state: state,
        onRetry: onRetry,
        builder: (context, s) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
          children: [
            Text('받을 알림', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
            Gap.h(AppSpacing.s8),
            MenuGroup(children: [
              for (final c in NotificationCategory.values)
                MenuRow(
                  title: c.label,
                  subtitle: c.description,
                  trailing: AppSwitch(
                    value: s.enabled.contains(c),
                    semanticLabel: c.label,
                    onChanged: (v) => onChanged(NotificationSettings(
                      enabled: v ? {...s.enabled, c} : ({...s.enabled}..remove(c)),
                      reminderTime: s.reminderTime,
                      reminderDays: s.reminderDays,
                    )),
                  ),
                ),
            ]),
            if (s.enabled.contains(NotificationCategory.studyReminder)) ...[
              Gap.h(AppSpacing.s24),
              Text('학습 리마인더', style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
              Gap.h(AppSpacing.s8),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('알림 시간', style: AppText.body14.bold)),
                        Material(
                          color: AppColors.surfaceSubtle,
                          borderRadius: AppRadius.all(AppRadius.r6),
                          child: InkWell(
                            borderRadius: AppRadius.all(AppRadius.r6),
                            onTap: () => _pickTime(context, s),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16, vertical: AppSpacing.s10),
                              child: Text(s.reminderTime.label, style: AppText.body14.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Gap.h(AppSpacing.s16),
                    Text('요일', style: AppText.body14.bold),
                    Gap.h(AppSpacing.s8),
                    Row(
                      spacing: AppSpacing.s6,
                      children: [
                        for (var d = 1; d <= 7; d++)
                          _DayChip(
                            label: _days[d - 1],
                            selected: s.reminderDays.contains(d),
                            onTap: () => onChanged(NotificationSettings(
                              enabled: s.enabled,
                              reminderTime: s.reminderTime,
                              reminderDays: s.reminderDays.contains(d) ? ({...s.reminderDays}..remove(d)) : {...s.reminderDays, d},
                            )),
                          ),
                      ],
                    ),
                    Gap.h(AppSpacing.s10),
                    Text('그날 이미 학습했으면 리마인더는 오지 않아요.', style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickTime(BuildContext context, NotificationSettings s) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderTime.hour, minute: s.reminderTime.minute),
    );
    if (picked == null) return;
    onChanged(NotificationSettings(
      enabled: s.enabled,
      reminderTime: TimeOfDayValue(picked.hour, picked.minute),
      reminderDays: s.reminderDays,
    ));
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      label: '$label요일',
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surfaceSubtle,
        borderRadius: AppRadius.all(AppRadius.r4),
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.all(AppRadius.r4),
          child: SizedBox.square(
            dimension: 32,
            child: Center(
              child: Text(label,
                  style: (selected ? AppText.caption12.bold : AppText.caption12)
                      .copyWith(color: selected ? AppColors.onPrimary : AppColors.textTertiary)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma App-학생 `로그인 관리` · `특정 기기 로그아웃` · `다른 기기 모두 로그아웃`.
class DevicesScreen extends StatelessWidget {
  const DevicesScreen({
    super.key,
    required this.state,
    required this.onBack,
    required this.onLogoutDevice,
    required this.onLogoutOthers,
    this.onRetry,
  });

  final ViewState<List<DeviceSession>> state;
  final VoidCallback onBack;
  final ValueChanged<DeviceSession> onLogoutDevice;
  final VoidCallback onLogoutOthers;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTopBar.back(title: '로그인 기기 관리', onBack: onBack),
      body: ViewStateBuilder<List<DeviceSession>>(
        state: state,
        onRetry: onRetry,
        builder: (context, list) {
          final others = list.where((d) => !d.current).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.s20, 0, AppSpacing.s20, AppSpacing.s24),
            children: [
              Text('모르는 기기가 있으면 로그아웃해 주세요. 로그아웃한 기기는 다시 로그인해야 써요.',
                  style: AppText.caption12.copyWith(color: AppColors.textSecondary)),
              Gap.h(AppSpacing.s20),
              Row(
                children: [
                  Expanded(child: Text('로그인된 기기 ${list.length}대', style: AppText.caption12.copyWith(color: AppColors.textSecondary))),
                  if (others > 0)
                    GestureDetector(
                      onTap: onLogoutOthers,
                      child: Text('다른 기기 모두 로그아웃', style: AppText.caption12.bold.copyWith(color: AppColors.error)),
                    ),
                ],
              ),
              Gap.h(AppSpacing.s8),
              MenuGroup(children: [
                for (final d in list)
                  _DeviceRow(device: d, onLogout: d.current ? null : () => onLogoutDevice(d)),
              ]),
            ],
          );
        },
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.device, required this.onLogout});

  final DeviceSession device;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12, vertical: AppSpacing.s12),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: AppColors.surfaceSubtle, borderRadius: AppRadius.all(AppRadius.r6)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s8),
              child: AppIcon(device.desktop ? AppIcons.desktop : AppIcons.mobile, size: 18, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  spacing: AppSpacing.s4,
                  children: [
                    Flexible(child: Text(device.name, style: AppText.body14.bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    if (device.current) const AppTag('이 기기', background: AppColors.primary, foreground: AppColors.onPrimary),
                  ],
                ),
                Text(device.detail, style: AppText.caption11.copyWith(color: AppColors.textTertiary)),
              ],
            ),
          ),
          if (onLogout != null) AppChipButton(label: '로그아웃', size: AppChipButtonSize.medium, onPressed: onLogout),
        ],
      ),
    );
  }
}

/// 특정 기기 로그아웃 확인.
Future<bool> showDeviceLogoutSheet(BuildContext context, {required String deviceName}) => showAppConfirmSheet(
      context,
      title: '$deviceName에서 로그아웃할까요?',
      message: '지금 쓰고 있는 이 기기는 로그인 상태로 남아요.',
      confirmLabel: '로그아웃',
      cancelLabel: '취소',
    );

/// 다른 기기 모두 로그아웃 확인.
Future<bool> showLogoutOthersSheet(BuildContext context, {required int count}) => showAppConfirmSheet(
      context,
      title: '다른 기기 $count대에서 로그아웃할까요?',
      message: '지금 쓰고 있는 이 기기는 로그인 상태로 남아요.',
      confirmLabel: '로그아웃',
      cancelLabel: '취소',
    );

/// Figma App-학생 `로그아웃`.
Future<bool> showLogoutSheet(BuildContext context) => showAppConfirmSheet(
      context,
      title: '로그아웃할까요?',
      message: '학습 기록은 그대로 남아 있어요.',
      confirmLabel: '로그아웃',
      cancelLabel: '취소',
    );

/// Figma App-학생 `탈퇴`.
Future<bool> showWithdrawSheet(BuildContext context) => showAppConfirmSheet(
      context,
      title: '정말 탈퇴할까요?',
      message: '학습 기록, 오답노트, 내 단어팩, XP와 랭킹 정보가 모두 삭제되고 되돌릴 수 없어요. '
          '같은 DataGSM 계정으로 다시 로그인하면 새 계정으로 시작해요.',
      confirmLabel: '탈퇴하기',
      cancelLabel: '취소',
      destructive: true,
    );
