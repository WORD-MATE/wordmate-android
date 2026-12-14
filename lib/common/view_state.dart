/// 서버에서 받아 오는 화면 데이터의 상태.
///
/// 화면 위젯은 데이터를 직접 불러오지 않고 이 값을 받아 그린다. 서버 연결 전에는
/// 라우터가 [ViewState.loading]을 넘기고, 연결 후에는 컨트롤러가 상태를 바꿔 넘긴다.
///
/// ```dart
/// WordPackListScreen(state: const ViewState.loading());
/// WordPackListScreen(state: ViewState.data(packs));
/// ```
sealed class ViewState<T> {
  const ViewState();

  const factory ViewState.loading() = ViewLoading<T>;
  const factory ViewState.data(T data) = ViewData<T>;
  const factory ViewState.failure(String message) = ViewFailure<T>;

  /// 데이터가 있으면 그 값, 아니면 null.
  T? get dataOrNull => switch (this) {
        ViewData(:final data) => data,
        _ => null,
      };

  bool get isLoading => this is ViewLoading<T>;
}

/// 불러오는 중.
final class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();
}

/// 불러온 데이터.
final class ViewData<T> extends ViewState<T> {
  const ViewData(this.data);

  final T data;
}

/// 불러오지 못함. [message]는 사용자에게 그대로 보여 줄 문구.
final class ViewFailure<T> extends ViewState<T> {
  const ViewFailure(this.message);

  final String message;
}
