import 'dart:convert';

import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/data/services/mal_xml_writer.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const anime = MalListEntry(
    malId: 1,
    type: MediaType.anime,
    title: 'Cowboy Bebop & <Friends> ]]> end',
    status: MediaListStatus.completed,
    progress: 26,
    score: 9,
    repeat: 2,
    notes: 'Great\u0001 show',
    startedAt: MalFuzzyDate(year: 2020, month: 3),
    completedAt: MalFuzzyDate(year: 2020, month: 4, day: 9),
  );
  const rewatch = MalListEntry(
    malId: 5,
    type: MediaType.anime,
    title: 'Trigun',
    status: MediaListStatus.repeating,
    progress: 3,
    score: 0,
  );
  const manga = MalListEntry(
    malId: 2,
    type: MediaType.manga,
    title: 'Berserk',
    status: MediaListStatus.current,
    progress: 120,
    progressVolumes: 12,
    score: 10,
    fallbackStartedAt: MalFuzzyDate(year: 2019, month: 1, day: 2),
  );

  MalXmlParseResult roundTrip(MediaType type, {bool fallback = true}) {
    final bytes = MalXmlWriter.buildBytes(
      username: 'haruo',
      type: type,
      entries: const [anime, rewatch, manga],
      useFallbackDates: fallback,
    );
    return MalImportService.parseXmlBytes(bytes);
  }

  test('anime XML reads back with the same entries', () {
    final parsed = roundTrip(MediaType.anime);

    expect(parsed.sourceUsername, 'haruo');
    expect(parsed.mangaEntries, isEmpty);
    expect(parsed.animeEntries, hasLength(2));

    final first = parsed.animeEntries.first;
    expect(first.malId, 1);
    expect(first.title, 'Cowboy Bebop & <Friends> ]] > end');
    expect(first.status, MediaListStatus.completed);
    expect(first.progress, 26);
    expect(first.score, 9);
    expect(first.repeat, 2);
    expect(first.notes, 'Great show');
    expect(first.startedAt, const MalFuzzyDate(year: 2020, month: 3));
    expect(first.completedAt, const MalFuzzyDate(year: 2020, month: 4, day: 9));

    final second = parsed.animeEntries.last;
    expect(second.status, MediaListStatus.repeating);
    expect(second.startedAt, isNull);
  });

  test('manga XML keeps volumes and uses fallback dates when asked', () {
    final parsed = roundTrip(MediaType.manga);
    expect(parsed.animeEntries, isEmpty);
    final entry = parsed.mangaEntries.single;
    expect(entry.malId, 2);
    expect(entry.status, MediaListStatus.current);
    expect(entry.progress, 120);
    expect(entry.progressVolumes, 12);
    expect(entry.score, 10);
    expect(entry.startedAt, const MalFuzzyDate(year: 2019, month: 1, day: 2));

    final withoutFallback = roundTrip(MediaType.manga, fallback: false);
    expect(withoutFallback.mangaEntries.single.startedAt, isNull);
  });

  test('writes MAL export headers, statuses and empty dates', () {
    final xml = MalXmlWriter.build(
      username: 'haruo',
      type: MediaType.anime,
      entries: const [anime, rewatch],
    );
    expect(xml, contains('<user_export_type>1</user_export_type>'));
    expect(xml, contains('<user_total_anime>2</user_total_anime>'));
    expect(xml, contains('<user_total_watching>1</user_total_watching>'));
    expect(xml, contains('<my_status>Watching</my_status>'));
    expect(xml, contains('<my_rewatching>1</my_rewatching>'));
    expect(xml, contains('<my_start_date>2020-03-00</my_start_date>'));
    expect(xml, contains('<my_start_date>0000-00-00</my_start_date>'));
    expect(utf8.encode(xml), isNotEmpty);
  });

  test('file names follow MAL and drop unsafe characters', () {
    expect(
      MalXmlWriter.fileName('haruo', MediaType.anime),
      'animelist_haruo.xml',
    );
    expect(
      MalXmlWriter.fileName('a/b c', MediaType.manga),
      'mangalist_a_b_c.xml',
    );
  });
}
