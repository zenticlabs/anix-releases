import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/sample_entries.dart';

void main() {
  final before = sampleEntry(id: 1).copyWith(score: 7);

  test('has only what differs, notes taken out included', () {
    final noted = before.copyWith(notes: 'good');
    final edit = EntryEdit(
      before: noted,
      after: noted.copyWith(notes: '', progress: 5),
    );
    expect(edit.notes, '');
    expect(edit.progress, 5);
    expect(edit.score, isNull);
    expect(edit.isEmpty, isFalse);
    expect(EntryEdit(before: before, after: before).isEmpty, isTrue);
    // No notes at all is the same as empty ones.
    expect(
      EntryEdit(
        before: before,
        after: before.copyWith(notes: ''),
      ).isEmpty,
      isTrue,
    );
  });

  test('goes over what the entry has become, and back, touching no more', () {
    final edit = EntryEdit(
      before: before,
      after: before.copyWith(
        score: 9,
        completedAt: const FuzzyDate(year: 2026, month: 12, day: 31),
      ),
    );
    final meanwhile = before.copyWith(progress: 8, repeat: 1);
    final edited = edit.applyTo(meanwhile);
    expect(edit.isLastWordOn(edited), isTrue);
    expect(edit.isLastWordOn(edited.copyWith(progress: 9)), isTrue);
    expect(edit.isLastWordOn(edited.copyWith(score: 8)), isFalse);
    expect((edited.score, edited.progress, edited.repeat), (9, 8, 1));
    final back = edit.reversed.applyTo(
      edited.copyWith(status: MediaListStatus.paused),
    );
    expect(back.score, 7);
    expect(back.completedAt, FuzzyDate.empty);
    expect(back.status, MediaListStatus.paused);
  });

  test('a category without a score is one at zero', () {
    expect(
      EntryEdit(
        before: before,
        after: before.copyWith(advancedScores: {'Story': 0}),
      ).advancedScores,
      isNull,
    );
    expect(
      EntryEdit(
        before: before,
        after: before.copyWith(advancedScores: {'Story': 8}),
      ).advancedScores,
      {'Story': 8},
    );
  });
}
