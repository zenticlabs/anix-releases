import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_milestones.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  ListMilestone? crossed(
    int completedBefore,
    int completedAfter, {
    int unitsBefore = 0,
    int unitsAfter = 0,
  }) => ListMilestone.crossed(
    before: ListTotals(completed: completedBefore, units: unitsBefore),
    after: ListTotals(completed: completedAfter, units: unitsAfter),
    type: MediaType.anime,
  );

  test('ListTotals counts completed titles and progress', () {
    final totals = ListTotals.of([
      sampleEntry(id: 1, status: MediaListStatus.completed, progress: 12),
      sampleEntry(id: 2, progress: 5),
    ]);
    expect(totals.completed, 1);
    expect(totals.units, 17);
  });

  test('reports the round number a single edit reaches', () {
    final milestone = crossed(99, 100)!;
    expect(milestone.kind, ListMilestoneKind.completed);
    expect(milestone.value, 100);
    expect(crossed(100, 101), isNull);
    expect(crossed(5, 9), isNull);
  });

  test('counts episode milestones and prefers a finished title', () {
    final units = crossed(3, 3, unitsBefore: 999, unitsAfter: 1000)!;
    expect(units.kind, ListMilestoneKind.units);
    expect(units.value, 1000);

    final both = crossed(9, 10, unitsBefore: 99, unitsAfter: 100)!;
    expect(both.kind, ListMilestoneKind.completed);
  });

  test('keeps going past the table in round steps', () {
    expect(crossed(499, 500)!.value, 500);
    expect(crossed(450, 451), isNull);
    expect(crossed(749, 750)!.value, 750);
    expect(crossed(0, 0, unitsBefore: 9999, unitsAfter: 10000)!.value, 10000);
  });

  test('never celebrates going down', () {
    expect(crossed(100, 99), isNull);
  });
}
