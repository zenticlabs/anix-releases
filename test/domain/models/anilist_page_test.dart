import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  AniListPage<int> parse(Object? json) => AniListPage.fromJson(
    json,
    field: 'users',
    page: 3,
    parse: (user) => user.integerOrNull('id'),
  );

  test('reads the items and where the page is', () {
    final page = parse({
      'pageInfo': {'hasNextPage': true, 'currentPage': 2, 'total': 90},
      'users': [
        {'id': 1},
        {'name': 'no id'},
        {'id': 2},
      ],
    });
    expect(page.items, [1, 2]);
    expect(page.hasNextPage, isTrue);
    expect(page.currentPage, 2);
    expect(page.total, 90);
  });

  test('an answer without the page is an empty last page', () {
    final page = parse(null);
    expect(page.items, isEmpty);
    expect(page.hasNextPage, isFalse);
    expect(page.currentPage, 3);
  });

  test('goes after what is shown, without repeating it', () {
    const page = AniListPage(items: [2, 3], hasNextPage: false, currentPage: 2);
    expect(page.after([1, 2], (id) => id), [1, 2, 3]);
  });
}
