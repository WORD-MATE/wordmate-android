import 'dart:ui';

import 'package:flutter/material.dart';

import '../../icons/app_icons.dart';
import '../../icons/brand.dart';
import '../../tokens/colors.dart';
import '../../tokens/spacing.dart';
import '../../tokens/typography.dart';
import '../controls/app_button.dart';

/// Figma `App/Navigation/Top-bar/*` — 높이 40(+상태 표시줄), 좌우 20,
/// 흰색 88% 배경에 배경 흐림 24.
///
/// - [AppTopBar.home]: 왼쪽 워드마크 (Top-bar/Home)
/// - [AppTopBar.back]: 뒤로 버튼 + 제목 (Top-bar/Back, Back-actions, Back-report)
/// - [AppTopBar.title]: 제목만 (Top-bar/Title)
///
/// 오른쪽 [actions]에는 보통 [AppIconButton]을 넣는다.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar._({super.key, this.leading, this.title, this.actions = const []});

  /// 홈 상단 바. 왼쪽에 워드마크.
  const AppTopBar.home({Key? key, List<Widget> actions = const []})
      : this._(key: key, leading: const BrandLockup(), actions: actions);

  /// 뒤로 버튼과 제목(Title 17 Bold).
  AppTopBar.back({Key? key, required String title, required VoidCallback onBack, List<Widget> actions = const []})
      : this._(
          key: key,
          leading: _BackButton(onBack),
          title: Text(title, style: AppText.title17, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: actions,
        );

  /// 탭 첫 화면처럼 제목만 있는 상단 바.
  AppTopBar.title({Key? key, required String title, List<Widget> actions = const []})
      : this._(
          key: key,
          title: Text(title, style: AppText.title20, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: actions,
        );

  final Widget? leading;
  final Widget? title;
  final List<Widget> actions;

  static const height = 40.0;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: ColoredBox(
          color: Palette.gray01.withValues(alpha: 0.88),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
                child: Row(
                  children: [
                    ?leading,
                    if (title != null) Expanded(child: Semantics(header: true, child: title!)) else const Spacer(),
                    ...actions,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `Button - 뒤로:margin` — 32×40 영역에 뒤로 아이콘.
class _BackButton extends StatelessWidget {
  const _BackButton(this.onBack);

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '뒤로',
      excludeSemantics: true,
      child: InkResponse(
        onTap: onBack,
        radius: 20,
        child: const SizedBox(
          width: 32,
          height: 40,
          child: Align(alignment: Alignment.centerLeft, child: AppIcon(AppIcons.arrowLeft)),
        ),
      ),
    );
  }
}

/// Figma `App/Navigation/Top-bar/Study-progress` — 학습 중 상단 바.
///
/// 일시정지 버튼 · 진행 막대(높이 4, 반경 2) · `1/10` 카운터(Body 13 SemiBold). 좌우 12, 간격 12.
class AppStudyProgressBar extends StatelessWidget implements PreferredSizeWidget {
  const AppStudyProgressBar({super.key, required this.current, required this.total, required this.onPause});

  /// 현재 문항 번호(1부터).
  final int current;
  final int total;
  final VoidCallback onPause;

  @override
  Size get preferredSize => const Size.fromHeight(AppTopBar.height);

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : (current / total).clamp(0.0, 1.0);
    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: AppTopBar.height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                AppIconButton(icon: AppIcons.pause, tooltip: '일시정지', onPressed: onPause),
                Expanded(
                  child: Semantics(
                    label: '진행률',
                    value: '$current/$total',
                    child: ClipRRect(
                      borderRadius: AppRadius.all(AppRadius.r2),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: AppColors.surfaceDisabled,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                ExcludeSemantics(
                  child: Text(
                    '$current/$total',
                    textAlign: TextAlign.right,
                    style: AppText.body13.semiBold.copyWith(color: AppColors.textTertiary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
