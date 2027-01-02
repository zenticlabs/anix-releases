import 'dart:async';

import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/features/my_list/view_models/title_sheet_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

final _today = FuzzyDate.fromDateTime(DateTime.now());

Future<TitleSheetViewModel> _sheetOf(
  MediaListEntry entry, {
  FutureOr<List<String>> categories = const [],
}) async {
  final (:vm, repo: _) = await myListOf([entry]);
  final sheet = TitleSheetViewModel(
    entry: entry,
    list: vm,
    scoringCategories: categories,
  );
  addTearDown(sheet.dispose);
  return sheet;
}

void main() {
  test('the last episode completes the title and one less undoes it', () async {
    final sheet = await _sheetOf(sampleEntry(progress: 12));
    sheet.setProgress(13);
    expect(sheet.entry.status, MediaListStatus.completed);
    expect(sheet.entry.completedAt, _today);
    sheet.setProgress(12);
    expect(sheet.entry.status, MediaListStatus.current);
    expect(sheet.entry.completedAt, FuzzyDate.empty);
    expect(sheet.canUndo, isFalse);
  });

  test('a look at Completed gives the episode back', () async {
    final sheet = await _sheetOf(sampleEntry(progress: 5));
    sheet.setStatus(MediaListStatus.completed);
    expect(sheet.entry.progress, 13);
    sheet.setStatus(MediaListStatus.paused);
    expect(sheet.entry.progress, 5);
    expect(sheet.entry.completedAt, FuzzyDate.empty);
  });

  test('a finished title keeps its day, and seen again starts over', () async {
    const day = FuzzyDate(year: 2020, month: 3, day: 1);
    final sheet = await _sheetOf(
      sampleEntry(
        progress: 13,
        status: MediaListStatus.completed,
      ).copyWith(startedAt: day, completedAt: day),
    );
    sheet
      ..setProgress(12)
      ..setProgress(13);
    expect(sheet.canUndo, isFalse);
    sheet.setStatus(MediaListStatus.repeating);
    expect(sheet.entry.progress, 0);
    expect(sheet.entry.completedAt, day);
  });

  test('only the first episode dates the start, never over a pick', () async {
    final started = await _sheetOf(sampleEntry());
    started.setProgress(5);
    expect(started.entry.startedAt, FuzzyDate.empty);

    final planned = await _sheetOf(
      sampleEntry(progress: 0, status: MediaListStatus.planning),
    );
    planned.setScore(9);
    expect(planned.entry.startedAt, FuzzyDate.empty);
    planned.setStatus(MediaListStatus.current);
    expect(planned.entry.startedAt, _today);
    const picked = FuzzyDate(year: 2025);
    planned
      ..setStartedAt(picked)
      ..setProgress(2);
    expect(planned.entry.startedAt, picked);
  });

  test('the scores by category make the overall one', () async {
    final sheet = await _sheetOf(
      sampleEntry(),
      categories: ['Story', 'Visuals'],
    );
    sheet
      ..setCategoryScore('Story', 9)
      ..setCategoryScore('Visuals', 8);
    expect(sheet.entry.score, 8.5);
    expect(sheet.pending.advancedScores, {'Story': 9.0, 'Visuals': 8.0});
  });

  test('a score given before the scale is known goes over to it', () async {
    addTearDown(() => ScoreScale.set('POINT_10_DECIMAL'));
    final scoring = Completer<List<String>>();
    final sheet = await _sheetOf(sampleEntry(), categories: scoring.future);
    sheet.setScore(9);
    ScoreScale.set('POINT_100');
    scoring.complete(const []);
    await sheet.ready;
    expect(sheet.pending.score, 90);
  });

  test('goes to AniList once when the app is left, and no more', () async {
    final entry = sampleEntry();
    final (:vm, :repo) = await myListOf([entry]);
    final sheet = TitleSheetViewModel(entry: entry, list: vm);
    addTearDown(sheet.dispose);
    await sheet.saveNow();
    expect(repo.saveCalls, 0);
    sheet.setScore(9);
    repo.failNextSave = true;
    await sheet.saveNow();
    expect(sheet.pending.score, 9);
    await sheet.saveNow();
    expect(repo.saveCalls, 2);
    expect(sheet.pending.isEmpty, isTrue);
    expect(sheet.canUndo, isTrue);
    // Taken back, it is told to AniList too.
    sheet.undo();
    expect(sheet.pending.score, entry.score);
  });
}
