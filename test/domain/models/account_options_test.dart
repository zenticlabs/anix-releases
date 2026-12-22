import 'package:anix/domain/models/account_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the Viewer options, defaulting what is missing', () {
    final options = AccountOptions.fromViewerJson({
      'options': {
        'titleLanguage': 'ENGLISH_STYLISED',
        'displayAdultContent': true,
      },
      'mediaListOptions': {'scoreFormat': 'POINT_5'},
    });
    expect(options.scoreFormat, 'POINT_5');
    expect(options.titleLanguage, 'ENGLISH_STYLISED');
    expect(options.baseTitleLanguage, 'ENGLISH');
    expect(options.staffNameLanguage, 'ROMAJI_WESTERN');
    expect(options.displayAdultContent, isTrue);
    expect(
      AccountOptions.fromViewerJson({'options': 'x'}),
      const AccountOptions(),
    );
  });

  test('changesTo sends only what changed', () {
    const current = AccountOptions();
    expect(current.changesTo(current), isEmpty);
    expect(
      current.changesTo(
        current.copyWith(scoreFormat: 'POINT_100', displayAdultContent: true),
      ),
      {'scoreFormat': 'POINT_100', 'displayAdultContent': true},
    );
  });
}
