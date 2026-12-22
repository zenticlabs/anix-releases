import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/l10n/domain_labels.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Media _media({String? status}) => Media(
  id: 1,
  type: MediaType.anime,
  title: const MediaTitle(userPreferred: 'Frieren'),
  format: 'TV',
  status: status,
  seasonYear: 2026,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('posterLine', () {
    test('says a title is releasing in place of its year', () {
      final line = _media(status: 'RELEASING').posterLine(l10n, withYear: true);
      expect(line, 'TV • ${l10n.releasing}');
    });

    test('shows the year of a finished title only when asked', () {
      final media = _media(status: 'FINISHED');
      expect(media.posterLine(l10n, withYear: true), 'TV • 2026');
      expect(media.posterLine(l10n), 'TV');
    });
  });
}
