import 'package:flutter/material.dart';

import '../../common/widgets/highlight_text.dart';
import '../../design_system/design_system.dart';

/// Figma App-학생 `로그인 페이지`.
///
/// 왼쪽 위 워드마크, 가운데 큰 `mate`(연두 띠), 아래 문구와 `DataGSM으로 로그인` 버튼.
/// DataGSM 로그인(PKCE)은 서버 연결 단계에서 [onLogin]에 붙인다.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.onLogin, this.loggingIn = false, this.errorMessage});

  final VoidCallback onLogin;

  /// 로그인 진행 중이면 버튼을 막는다.
  final bool loggingIn;

  /// 로그인 실패 안내(예: 정지된 계정).
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.s20, AppSpacing.s12, AppSpacing.s20, AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: Alignment.centerLeft, child: BrandLockup(height: 22)),
              const Spacer(),
              const _BigMate(),
              const Spacer(),
              HighlightText('매일 10분,\n단어로 [[겨루고]] 성장하기', style: AppText.title20.extraBold),
              Gap.h(AppSpacing.s20),
              if (errorMessage != null) ...[
                Text(errorMessage!, style: AppText.body13.copyWith(color: AppColors.error)),
                Gap.h(AppSpacing.s12),
              ],
              _DataGsmButton(onPressed: loggingIn ? null : onLogin),
            ],
          ),
        ),
      ),
    );
  }
}

/// 가운데 큰 `mate` — 글자 아래쪽 20%에 연두 띠(그라데이션 01).
class _BigMate extends StatelessWidget {
  const _BigMate();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Align(
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppGradients.limeBand),
          child: Text('mate', style: AppText.display96.copyWith(letterSpacing: -4, height: 1)),
        ),
      ),
    );
  }
}

/// `D DataGSM으로 로그인` — 높이 52, 보조배경, 반경 6.
class _DataGsmButton extends StatelessWidget {
  const _DataGsmButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      child: Material(
        color: AppColors.surfaceSubtle,
        borderRadius: AppRadius.all(AppRadius.r6),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            height: 52,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s8,
              children: [
                if (onPressed == null)
                  const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.textPrimary))
                else
                  Text('D', style: AppText.title17.black.copyWith(height: 1)),
                Text('DataGSM으로 로그인', style: AppText.body14.bold.copyWith(letterSpacing: 0)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
