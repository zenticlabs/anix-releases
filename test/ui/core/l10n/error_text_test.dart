import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final pt = lookupAppLocalizations(const Locale('pt'));
  final en = lookupAppLocalizations(const Locale('en'));

  test('every error code has text in every language', () {
    for (final l10n in AppLocalizations.supportedLocales.map(
      lookupAppLocalizations,
    )) {
      for (final code in AniListErrorCode.values) {
        expect(l10n.errorText(AniListException(code)), isNotEmpty);
      }
      for (final code in MalImportErrorCode.values) {
        expect(l10n.errorText(MalImportException(code)), isNotEmpty);
      }
    }
  });

  test('errorText fills in details and hides unknown errors', () {
    expect(
      pt.errorText(
        const AniListException(
          AniListErrorCode.rateLimited,
          retryAfterSeconds: 12,
        ),
      ),
      contains('12s'),
    );
    expect(
      en.errorText(
        const AniListException(AniListErrorCode.userNotFound, detail: 'bob'),
      ),
      'User "bob" not found.',
    );
    expect(en.errorText(Exception('secret')), en.errorUnexpected);
    expect(pt.errorTextOrNull(null), isNull);
  });
}
