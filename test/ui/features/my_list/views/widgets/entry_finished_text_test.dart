import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_finished_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MediaListEntry done({
    MediaType type = MediaType.anime,
    int units = 28,
    int days = 18,
  }) {
    final end = DateTime(2026, 3, 20);
    return MediaListEntry(
      id: 1,
      mediaId: 1,
      status: MediaListStatus.completed,
      score: 9.5,
      progress: units,
      notes: 'The exam arc\nis the best of the year, to see again some day.',
      startedAt: FuzzyDate.fromDateTime(
        DateTime(end.year, end.month, end.day - days),
      ),
      completedAt: FuzzyDate.fromDateTime(end),
      media: Media(
        id: 1,
        type: type,
        title: const MediaTitle(userPreferred: 'Frieren: Beyond the End'),
        episodes: type == MediaType.anime ? units : null,
        chapters: type == MediaType.manga ? units : null,
        duration: type == MediaType.anime ? 24 : null,
      ),
    );
  }

  test('says each length in its own words', () {
    final pt = lookupAppLocalizations(const Locale('pt'));
    expect(entryFinishedAmount(pt, done()), '11 horas em 18 dias');
    expect(entryFinishedAmount(pt, done(units: 1)), '24 min');
    expect(
      entryFinishedAmount(
        pt,
        done(type: MediaType.manga, units: 1200, days: 60),
      ),
      '1.200 capítulos em 2 meses',
    );
    expect(entryFinishedAmount(pt, done(days: 800)), '11 horas em 2 anos');
  });
}
