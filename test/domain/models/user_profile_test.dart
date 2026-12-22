import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'parses stats.activityHistory sorted chronologically and clamps level',
    () {
      final profile = UserProfile.fromJson({
        'id': 1,
        'name': 'animefan',
        'stats': {
          'activityHistory': [
            {'date': 1796515200, 'amount': 2, 'level': 8},
            {'date': 1783292400, 'amount': 1, 'level': 1},
            {'date': 0, 'amount': 5, 'level': 2},
          ],
        },
      });

      expect(profile.activityHistory, hasLength(2));
      expect(profile.activityHistory.first.date, 1783292400);
      expect(profile.activityHistory.last.date, 1796515200);
      expect(profile.activityHistory.last.level, 4);
    },
  );

  test('MediaStatsSummary parses statuses and studios cleanly', () {
    final stats = MediaStatsSummary.fromJson({
      'count': 120,
      'meanScore': 78.5,
      'minutesWatched': 50000,
      'episodesWatched': 2000,
      'statuses': [
        {'status': 'COMPLETED', 'count': 90},
        {'status': 'CURRENT', 'count': 10},
        {'status': 'DROPPED', 'count': 0},
      ],
      'studios': [
        {
          'count': 14,
          'meanScore': 84.2,
          'studio': {'id': 1, 'name': 'Madhouse', 'isAnimationStudio': true},
        },
      ],
    });

    expect(stats.statuses, hasLength(2));
    expect(stats.statuses.first.status, 'COMPLETED');
    expect(stats.studios, hasLength(1));
    expect(stats.studios.first.name, 'Madhouse');
  });

  test(
    'MediaStatsSummary parses enriched statuses, lengths, releaseYears and Media.source',
    () {
      final media = Media.fromJson({
        'id': 99,
        'type': 'ANIME',
        'source': 'LIGHT_NOVEL',
        'title': {'userPreferred': 'Re:Zero'},
      });
      expect(media.source, 'LIGHT_NOVEL');
      expect(mediaSourceLabel(ptL10n, media.source), 'Light Novel');

      final stats = MediaStatsSummary.fromJson({
        'count': 134,
        'meanScore': 70.0,
        'minutesWatched': 105388,
        'episodesWatched': 4342,
        'statuses': [
          {
            'status': 'COMPLETED',
            'count': 96,
            'meanScore': 74.3,
            'minutesWatched': 72232,
          },
          {
            'status': 'PLANNING',
            'count': 34,
            'meanScore': 0,
            'minutesWatched': 0,
          },
        ],
        'lengths': [
          {
            'length': null,
            'count': 2,
            'meanScore': 72.5,
            'minutesWatched': 28191,
          },
          {
            'length': '101+',
            'count': 9,
            'meanScore': 75.0,
            'minutesWatched': 32711,
          },
          {
            'length': '7-16',
            'count': 76,
            'meanScore': 67.4,
            'minutesWatched': 23590,
          },
          {'length': '1', 'count': 16, 'meanScore': 0, 'minutesWatched': 1591},
        ],
        'releaseYears': [
          {
            'releaseYear': 2025,
            'count': 14,
            'meanScore': 66.0,
            'minutesWatched': 5518,
          },
          {
            'releaseYear': 1999,
            'count': 1,
            'meanScore': 75.0,
            'minutesWatched': 27984,
          },
          {
            'releaseYear': 2023,
            'count': 17,
            'meanScore': 70.8,
            'minutesWatched': 5884,
          },
        ],
      });

      expect(stats.statuses.first.minutesWatched, 72232);
      expect(stats.statuses.first.daysWatched, closeTo(50.16, 0.02));

      expect(stats.lengths.map((l) => l.length).toList(), [
        '1',
        '7-16',
        '101+',
        null,
      ]);

      expect(stats.releaseYears.map((y) => y.releaseYear).toList(), [
        1999,
        2023,
        2025,
      ]);
    },
  );
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
