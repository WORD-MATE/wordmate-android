import 'package:flutter/material.dart';

import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'app_status.dart';

/// 점검·강제 업데이트 안내. 뒤로 갈 곳 없이 이 화면만 남는다.
class AppBlockedScreen extends StatelessWidget {
  const AppBlockedScreen({super.key, required this.block, required this.onRetry, required this.onUpdate});

  final AppBlock block;

  /// 점검이 끝났는지 다시 확인한다.
  final VoidCallback onRetry;

  /// 스토어를 연다.
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) {
    final view = switch (block) {
      MaintenanceBlock(:final message, :final endsAt) => AppEmptyView(
          title: '서버 점검 중이에요',
          message: [
            message ?? '더 나은 서비스를 위해 점검하고 있어요.',
            if (endsAt != null) '${formatKstDateTime(endsAt)}에 끝날 예정이에요.',
          ].join('\n'),
          action: AppButton(label: '다시 확인', size: AppButtonSize.small, variant: AppButtonVariant.secondary, onPressed: onRetry),
        ),
      UpdateRequiredBlock() => AppEmptyView(
          title: '업데이트가 필요해요',
          message: '새 버전으로 업데이트해야 계속 쓸 수 있어요.',
          action: AppButton(label: '업데이트', size: AppButtonSize.small, onPressed: onUpdate),
        ),
    };
    return PopScope(canPop: false, child: Scaffold(body: SafeArea(child: view)));
  }
}

/// 업데이트 권장 안내. `업데이트`를 누르면 true.
Future<bool> showUpdateRecommendedSheet(BuildContext context) => showAppConfirmSheet(
      context,
      title: '새 버전이 나왔어요',
      message: '업데이트하면 새 기능과 개선 사항을 쓸 수 있어요.',
      confirmLabel: '업데이트',
      cancelLabel: '나중에',
    );

/// `12월 14일 18:00` — 한국 시각.
String formatKstDateTime(DateTime instant) {
  final kst = instant.toUtc().add(const Duration(hours: 9));
  String two(int v) => v.toString().padLeft(2, '0');
  return '${kst.month}월 ${kst.day}일 ${two(kst.hour)}:${two(kst.minute)}';
}
