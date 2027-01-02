import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Map<String, String> facts(Map<String, dynamic> json) => {
    for (final fact in Media.fromJson(json).facts(l10n)) fact.label: fact.value,
  };

  const anime = {
    'id': 1,
    'type': 'ANIME',
    'format': 'TV',
    'status': 'FINISHED',
    'season': 'FALL',
    'seasonYear': 2023,
    'duration': 24,
    'episodes': 28,
    'title': {
      'userPreferred': 'Sousou no Frieren',
      'romaji': 'Sousou no Frieren',
      'english': 'Frieren',
      'native': '葬送のフリーレン',
    },
    'startDate': {'year': 2023, 'month': 9, 'day': 29},
    'endDate': {'year': 2024, 'month': 3, 'day': 22},
  };

  test('the line under the name', () {
    expect(Media.fromJson(anime).headline(l10n), 'TV • Fall 2023 • 24 min');
    expect(
      Media.fromJson(const {
        'id': 2,
        'type': 'MANGA',
        'format': 'MANGA',
        'status': 'RELEASING',
        'startDate': {'year': 2020},
      }).headline(l10n),
      'Manga • 2020 • Releasing',
    );
  });

  test('the names are those the page does not say yet', () {
    final known = facts(anime);
    expect(known['English'], 'Frieren');
    expect(known['Native'], '葬送のフリーレン');
    expect(known, isNot(contains('Romaji')));
    expect(known['Episodes'], '28');
    expect(known['Aired'], 'Sep 29, 2023 – Mar 22, 2024');
    expect(known['Status'], 'Finished');
  });

  test('says what goes on', () {
    expect(
      facts({...anime, 'status': 'RELEASING', 'endDate': null})['Aired'],
      'Sep 29, 2023 – now',
    );
  });

  test('a premiere says as much of the date as is known', () {
    String? line(Object? date) => Media.fromJson({
      'id': 1,
      'status': 'NOT_YET_RELEASED',
      'startDate': date,
    }).premiereDate(l10n);
    expect(line({'year': 2027, 'month': 10}), 'Oct 2027');
    expect(line({'year': 2027}), '2027');
    expect(line(null), isNull);
    expect(Media.fromJson(anime).premiereDate(l10n), isNull);
    expect(fuzzyDateLabel(l10n, const FuzzyDate()), isNull);
  });

  test('the days to a premiere need its day', () {
    int? days(Object? date, [String status = 'NOT_YET_RELEASED']) =>
        Media.fromJson({
          'id': 1,
          'status': status,
          'startDate': date,
        }).daysToPremiere(DateTime(2026, 12, 27, 22));
    const day = {'year': 2027, 'month': 1, 'day': 10};
    expect(days(day), 14);
    expect(days({'year': 2026, 'month': 12, 'day': 27}), 0);
    expect(days({'year': 2026, 'month': 12, 'day': 1}), isNull);
    expect(days({'year': 2027, 'month': 1}), isNull);
    expect(days(day, 'RELEASING'), isNull);
  });

  test('the studio is said when it is one', () {
    Media by(List<String> main) => Media.fromJson({
      ...anime,
      'studios': {
        'edges': [
          for (final (i, name) in [...main, 'Aniplex'].indexed)
            {
              'isMain': i < main.length,
              'node': {'id': i + 1, 'name': name},
            },
        ],
      },
    });
    expect(by(['Madhouse']).mainStudio?.name, 'Madhouse');
    expect(by(['Madhouse', 'Bones']).mainStudio, isNull);
  });
}
