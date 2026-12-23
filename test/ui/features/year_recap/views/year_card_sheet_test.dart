import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/share_card_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/image_share_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/share_card_kind.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/models/year_card_style.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/year_recap/view_models/year_card_view_model.dart';
import 'package:anix/ui/features/year_recap/views/widgets/year_share_card.dart';
import 'package:anix/ui/features/year_recap/views/year_card_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/year_samples.dart';

YearRecap _recap(List<MediaListEntry> entries) =>
    YearRecap.of(entries, year: 2026, scoreFormat: 'POINT_10');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks a look, remembers it and fits large text', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = ShareCardRepository(
      storage: AuthStorageService(),
      shareService: ImageShareService(),
    );
    final vm = YearCardViewModel(
      repository: repository,
      recap: _recap([finished(1, score: 9)]),
      profile: const UserProfile(id: 1, name: 'bia'),
    );
    addTearDown(vm.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: Scaffold(
          body: Align(
            alignment: Alignment.bottomCenter,
            child: YearCardSheet(viewModel: vm),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(vm.style, YearCardStyle.poster);

    // Suri is only there for who asks.
    expect(vm.showsSuri, isFalse);
    await tester.tap(find.text('Show Suri'));
    await tester.pumpAndSettle();
    expect(vm.showsSuri, isTrue);
    expect(await repository.loadShowsSuri(), isTrue);

    await tester.tap(find.text('Podium'));
    await tester.pumpAndSettle();
    expect(vm.style, YearCardStyle.podium);
    expect(await repository.loadStyle(ShareCardKind.year), 'podium');
    expect(find.text('Show Suri').hitTestable(), findsNothing);

    final button = tester.getRect(find.text('Share image'));
    await tester.tap(find.text('Months'));
    await tester.pumpAndSettle();
    expect(find.text('Show Suri').hitTestable(), findsNothing);
    expect(tester.getRect(find.text('Share image')), button);
    // Past the wait for pictures.
    await tester.pump(const Duration(seconds: 9));
  });

  const endless = 'A Title That Never Ends, Because Light Novels Exist and How';
  final cases = <String, List<MediaListEntry>>{
    'one title without a score, month or length': [
      finished(1, month: null, minutes: null),
    ],
    'two titles': [finished(1, score: 9), finished(2, score: 8, month: 3)],
    'only manga': [
      finished(1, type: MediaType.manga, units: 1200, genres: ['Drama']),
    ],
    'everything at its longest': [
      for (var i = 1; i <= 1300; i++)
        finished(
          i,
          month: i % 12 + 1,
          score: 9,
          units: 300,
          title: '$endless $i',
          type: i.isEven ? MediaType.anime : MediaType.manga,
          genres: ['Mahou Shoujo', 'Slice of Life', 'Psychological'],
        ),
    ],
  };
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('every look holds every year ($locale)', (tester) async {
      for (final MapEntry(key: name, value: entries) in cases.entries) {
        for (final (style, showsSuri) in [
          for (final style in YearCardStyle.values) (style, false),
          (YearCardStyle.poster, true),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Center(
                child: YearShareCard(
                  recap: _recap(entries),
                  profile: const UserProfile(
                    id: 1,
                    name: 'WWWWWWWWWWWWWWWWWWWW',
                  ),
                  style: style,
                  showsSuri: showsSuri,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$name, $style');
        }
      }
    });
  }
}
