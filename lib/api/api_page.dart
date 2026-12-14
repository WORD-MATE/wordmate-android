import 'json_reader.dart';

/// 커서 페이지 목록 응답 `{ items, nextCursor }`.
///
/// 다음 페이지는 `?cursor={nextCursor}&size=`로 요청한다. [nextCursor]가 null이면 마지막 페이지.
class CursorPage<T> {
  const CursorPage({required this.items, this.nextCursor});

  factory CursorPage.fromJson(Object? json, T Function(Object? item) itemFromJson) {
    final map = JsonReader.map(json, 'CursorPage');
    return CursorPage(
      items: JsonReader.list(map, 'items').map(itemFromJson).toList(growable: false),
      nextCursor: JsonReader.stringOrNull(map, 'nextCursor'),
    );
  }

  final List<T> items;
  final String? nextCursor;

  bool get hasMore => nextCursor != null;

  /// 서버 기본 페이지 크기.
  static const defaultSize = 20;

  /// 서버가 받는 최대 페이지 크기.
  static const maxSize = 50;
}

/// 전체 개수가 있는 목록 응답 `{ items, totalCount }`.
class Page<T> {
  const Page({required this.items, required this.totalCount});

  factory Page.fromJson(Object? json, T Function(Object? item) itemFromJson) {
    final map = JsonReader.map(json, 'Page');
    return Page(
      items: JsonReader.list(map, 'items').map(itemFromJson).toList(growable: false),
      totalCount: JsonReader.integer(map, 'totalCount'),
    );
  }

  final List<T> items;
  final int totalCount;
}
