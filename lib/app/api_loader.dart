import 'package:flutter/widgets.dart';

import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../common/view_state.dart';
import 'app_services.dart';

/// 서버에서 값을 불러와 화면에 [ViewState]로 넘긴다.
///
/// 화면 위젯은 그대로 두고 라우트에서 감싼다. 실패하면 [ViewFailure]에 사용자용 문구를 담고,
/// `builder`가 받는 `reload`를 화면의 `onRetry`에 넘기면 다시 불러온다.
///
/// ```dart
/// ApiLoader<List<FaqEntry>>(
///   load: fetchFaqs,
///   builder: (context, state, reload) => FaqScreen(state: state, onRetry: reload),
/// );
/// ```
class ApiLoader<T> extends StatefulWidget {
  const ApiLoader({super.key, required this.load, required this.builder});

  final Future<T> Function(ApiClient api) load;
  final Widget Function(BuildContext context, ViewState<T> state, VoidCallback reload) builder;

  @override
  State<ApiLoader<T>> createState() => _ApiLoaderState<T>();
}

class _ApiLoaderState<T> extends State<ApiLoader<T>> {
  ViewState<T> _state = const ViewState.loading();
  bool _started = false;

  /// 늦게 끝난 이전 요청이 새 결과를 덮지 않게 한다.
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  void _reload() {
    setState(() => _state = const ViewState.loading());
    _load();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final api = AppServicesScope.of(context).api;
    ViewState<T> next;
    try {
      next = ViewState.data(await widget.load(api));
    } on ApiException catch (e) {
      next = ViewState.failure(e.message);
    }
    if (mounted && generation == _generation) setState(() => _state = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _state, _reload);
}
