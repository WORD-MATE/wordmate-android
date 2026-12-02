import 'package:flutter/material.dart';

import '../../design_system/design_system.dart';
import '../view_state.dart';

/// [ViewState]에 따라 로딩 · 오류 · 빈 화면 · 내용을 고른다.
///
/// [isEmpty]가 true를 돌려주면 [empty]를 그린다. [empty]가 없으면 내용을 그대로 그린다.
class ViewStateBuilder<T> extends StatelessWidget {
  const ViewStateBuilder({
    super.key,
    required this.state,
    required this.builder,
    this.onRetry,
    this.isEmpty,
    this.empty,
    this.loading,
  });

  final ViewState<T> state;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback? onRetry;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  /// 기본 로딩 표시 대신 쓸 위젯 (예: 카드 모양 자리 표시).
  final Widget? loading;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      ViewLoading() => loading ?? const AppLoadingView(),
      ViewFailure(:final message) => AppErrorView(message: message, onRetry: onRetry),
      ViewData(:final data) when empty != null && (isEmpty?.call(data) ?? false) => empty!,
      ViewData(:final data) => builder(context, data),
    };
  }
}

/// 가운데 작은 원형 진행 표시.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.s40),
        child: SizedBox.square(
          dimension: 28,
          child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.primary, semanticsLabel: '불러오는 중'),
        ),
      ),
    );
  }
}

/// 빈 목록 안내 — 아이콘 · 제목(Body 15 Bold) · 설명(Body 13, 흐린문자) · 선택 버튼.
class AppEmptyView extends StatelessWidget {
  const AppEmptyView({super.key, required this.title, this.message, this.icon, this.action});

  final String title;
  final String? message;
  final AppIconData? icon;

  /// 보통 [AppButton] 작은 크기.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s8,
          children: [
            if (icon != null) AppIcon(icon!, size: 40, color: AppColors.textTertiary),
            Text(title, textAlign: TextAlign.center, style: AppText.body15.bold),
            if (message != null)
              Text(message!, textAlign: TextAlign.center, style: AppText.body13.copyWith(color: AppColors.textTertiary)),
            if (action != null) ...[Gap.h(AppSpacing.s8), action!],
          ],
        ),
      ),
    );
  }
}

/// 불러오기 실패 안내와 `다시 시도`.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return AppEmptyView(
      title: '불러오지 못했어요',
      message: message,
      action: onRetry == null
          ? null
          : AppButton(label: '다시 시도', size: AppButtonSize.small, variant: AppButtonVariant.secondary, onPressed: onRetry),
    );
  }
}
