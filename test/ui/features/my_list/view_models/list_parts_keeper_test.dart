import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/list_parts_keeper.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

void main() {
  MediaListEntry entry(int id, MediaListStatus status) =>
      sampleEntry(id: id, status: status);
  Map<MediaListStatus, List<int>> split(
    ListPartsKeeper keeper,
    Object key,
    List<MediaListEntry> entries,
  ) => {
    for (final part in keeper.split(key, entries, partOf: (e) => e.status))
      part.status: [for (final entry in part.entries) entry.mediaId],
  };

  test('the parts follow the tabs, without the empty ones', () {
    final parts = split(ListPartsKeeper(), 1, [
      entry(1, MediaListStatus.dropped),
      entry(2, MediaListStatus.planning),
      entry(3, MediaListStatus.current),
    ]);
    expect(parts.keys, [
      MediaListStatus.current,
      MediaListStatus.planning,
      MediaListStatus.dropped,
    ]);
  });

  test('a title that changes status opens its new part, once', () {
    final keeper = ListPartsKeeper();
    split(keeper, 1, [
      entry(1, MediaListStatus.current),
      entry(2, MediaListStatus.planning),
      entry(3, MediaListStatus.planning),
    ]);
    expect(keeper.moves, 0);
    final started = [
      entry(1, MediaListStatus.current),
      entry(3, MediaListStatus.planning),
      entry(2, MediaListStatus.current),
    ];
    for (var i = 0; i < 2; i++) {
      expect(split(keeper, 1, started), {
        MediaListStatus.current: [502, 501],
        MediaListStatus.planning: [503],
      });
      expect(keeper.moves, 1);
    }
    // Opened again, it is where the order puts it.
    expect(split(keeper, 2, started)[MediaListStatus.current], [501, 502]);
  });

  test('All opens in parts, unless another order was picked', () async {
    final (:vm, repo: _) = await myListOf([entry(1, MediaListStatus.current)]);
    vm.setSelectedStatus(null);
    expect(vm.isInParts, isTrue);
    vm.setDefaultSort(null, ListSortOption.title);
    vm
      ..setSelectedStatus(MediaListStatus.current)
      ..setSelectedStatus(null);
    expect(vm.sortOption, ListSortOption.title);
    vm.dispose();
  });
}
