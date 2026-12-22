import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_genre_overview_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';

void main() {
  testWidgets(
    'ProfileGenreOverviewCard renders DNA bar, switches selected genre, and has zero overflow at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 820);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const genres = [
        GenreStat(
          genre: 'Comedy',
          count: 204,
          meanScore: 76.2,
          minutesWatched: 10000,
        ),
        GenreStat(
          genre: 'Action',
          count: 196,
          meanScore: 75.8,
          minutesWatched: 9500,
        ),
        GenreStat(
          genre: 'Fantasy',
          count: 174,
          meanScore: 77.1,
          minutesWatched: 8500,
        ),
        GenreStat(
          genre: 'Romance',
          count: 158,
          meanScore: 78.4,
          minutesWatched: 7000,
        ),
        GenreStat(
          genre: 'Drama',
          count: 129,
          meanScore: 80.5,
          minutesWatched: 6000,
        ),
      ];

      await tester.pumpWidget(
        wrapScrollableCard(
          textScale: 1.6,
          const ProfileGenreOverviewCard(genres: genres, totalMediaCount: 378),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Top Genres'), findsOneWidget);
      expect(find.textContaining('7.6'), findsOneWidget);

      await tester.tap(find.text('Drama'));
      await tester.pumpAndSettle();

      expect(find.textContaining('8.1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
