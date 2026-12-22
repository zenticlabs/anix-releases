import 'package:anix/domain/utils/json_reading.dart';

/// One page of a list AniList gives in parts (its `Page` queries).
class AniListPage<T extends Object> {
  const AniListPage({
    required this.items,
    required this.hasNextPage,
    required this.currentPage,
    this.total = 0,
  });

  /// Reads the [field] items of a `Page` answer, leaving out the ones [parse]
  /// gives null for. [page] is the one that was asked for.
  factory AniListPage.fromJson(
    Object? json, {
    required String field,
    required int page,
    required T? Function(Map<String, dynamic> json) parse,
  }) {
    final map = json is Map<String, dynamic> ? json : const <String, dynamic>{};
    final info = map.object('pageInfo');
    final items = [for (final item in map.objects(field)) ?parse(item)];
    return AniListPage(
      items: items,
      hasNextPage: info.flag('hasNextPage'),
      currentPage: info.integer('currentPage', page),
      total: info.integer('total', items.length),
    );
  }

  final List<T> items;
  final bool hasNextPage;
  final int currentPage;

  /// How many items all the pages have, when the query asks for it.
  final int total;

  /// [shown] followed by this page's items, without the ones already there:
  /// items move to another page when new ones arrive.
  List<T> after(List<T> shown, int Function(T item) idOf) {
    final known = {for (final item in shown) idOf(item)};
    return [
      ...shown,
      for (final item in items)
        if (!known.contains(idOf(item))) item,
    ];
  }
}
