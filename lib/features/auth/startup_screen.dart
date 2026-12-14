import 'package:flutter/material.dart';

import '../../api/api_exception.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import '../app_status/app_status.dart';
import 'start_destination.dart';

/// 앱을 열면 처음 뜨는 화면.
///
/// 서버 상태(점검·업데이트)를 먼저 확인하고, 막혀 있으면 [onBlocked]. 업데이트 권장이면
/// [onUpdateRecommended]를 기다린 뒤 로그인 상태를 확인해 [onResolved]로 다음 화면을 알린다.
///
/// 서버에 닿지 못하면 오류와 `다시 시도`를 보여 준다.
class StartupScreen extends StatefulWidget {
  const StartupScreen({
    super.key,
    required this.checkStatus,
    required this.resolve,
    required this.onBlocked,
    required this.onUpdateRecommended,
    required this.onResolved,
  });

  /// 서버 상태를 묻는 함수. 보통 [fetchAppStatus].
  final Future<AppStatus> Function() checkStatus;

  /// 처음 화면을 정하는 함수. 보통 [resolveStartDestination].
  final Future<StartDestination> Function() resolve;

  final ValueChanged<AppBlock> onBlocked;

  /// 업데이트 권장 안내. 사용자가 닫으면 이어서 시작한다.
  final Future<void> Function(String? storeUrl) onUpdateRecommended;

  final ValueChanged<StartDestination> onResolved;

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _retry() {
    setState(() => _error = null);
    _start();
  }

  Future<void> _start() async {
    try {
      final status = await widget.checkStatus();
      if (!mounted) return;
      if (status.block case final block?) return widget.onBlocked(block);
      if (status.updateStatus == UpdateStatus.recommended) await widget.onUpdateRecommended(status.storeUrl);

      final destination = await widget.resolve();
      if (mounted) widget.onResolved(destination);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      body: SafeArea(
        child: error == null
            ? const Center(child: BrandLockup(height: 28))
            : AppErrorView(message: error, onRetry: _retry),
      ),
    );
  }
}
