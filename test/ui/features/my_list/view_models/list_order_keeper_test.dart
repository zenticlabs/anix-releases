import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/list_order_keeper.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/sample_entries.dart';

void main() {
  final a = sampleEntry(id: 1), b = sampleEntry(id: 2), c = sampleEntry(id: 3);
  List<int> ids(List<MediaListEntry> entries) => [
    for (final entry in entries) entry.id,
  ];

  test('titles stay where they are until the list opens again', () {
    final order = ListOrderKeeper();
    expect(ids(order.arrange('x', [a, b, c])), [1, 2, 3]);
    expect(ids(order.arrange('x', [c, a, b])), [1, 2, 3]);
    order.forget();
    expect(ids(order.arrange('x', [c, a, b])), [3, 1, 2]);
    expect(ids(order.arrange('y', [a, b, c])), [1, 2, 3]);
  });

  test('opens with the title to go on from', () {
    expect(ids(ListOrderKeeper().arrange('x', [a, b, c], firstId: c.mediaId)), [
      3,
      1,
      2,
    ]);
    expect(ids(ListOrderKeeper().arrange('x', [a, b], firstId: 9)), [1, 2]);
  });

  test('what leaves keeps its place, and what comes follows its neighbor', () {
    final order = ListOrderKeeper()..arrange('x', [a, b, c]);
    expect(ids(order.arrange('x', [a, c], leaving: [b])), [1, 2, 3]);
    final d = sampleEntry(id: 4);
    expect(ids(order.arrange('x', [a, d, c])), [1, 4, 3]);
    expect(ids(order.arrange('x', [b, a, d, c])), [2, 1, 4, 3]);
  });

  test('a change that moves nothing needs no order', () {
    final order = ListOrderKeeper();
    expect(order.refresh('x', [a, b, c]), isNull, reason: 'none was taken');
    order.arrange('x', [c, a, b]);
    final marked = a.copyWith(progress: a.progress + 1);
    expect(order.refresh('x', [marked, b, c]), [c, marked, b]);
    expect(order.refresh('y', [a, b, c]), isNull);

    expect(ids(order.refresh('x', [a, c], leaving: [b])!), [3, 1, 2]);
    expect(ids(order.refresh('x', [a, c])!), [3, 1], reason: 'b has left');
    expect(order.refresh('x', [a, b, c]), isNull, reason: 'b is new here');
    expect(ids(order.arrange('x', [a, b, c])), [3, 1, 2]);
    order.forget();
    expect(order.refresh('x', [a, b, c]), isNull);
  });
}
