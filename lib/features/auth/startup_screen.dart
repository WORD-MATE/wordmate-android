import 'package:flutter/material.dart';

import '../../api/api_exception.dart';
import '../../common/widgets/state_views.dart';
import '../../design_system/design_system.dart';
import 'start_destination.dart';

/// 앱을 열면 처음 뜨는 화면. 로그인 상태를 확인하고 [onResolved]로 다음 화면을 알린다.
///
/// 서버에 닿지 못하면 오류와 `다시 시도`를 보여 준다.
class StartupScreen extends StatefulWidget {
  const StartupScreen({super.key, required this.resolve, required this.onResolved});

  /// 처음 화면을 정하는 함수. 보통 [resolveStartDestination].
  final Future<StartDestination> Function() resolve;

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
