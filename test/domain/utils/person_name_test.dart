import 'package:anix/domain/utils/person_name.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prefers the account form of a name, then the full one', () {
    expect(
      preferredName({'full': 'Eren Yeager', 'userPreferred': 'エレン'}),
      'エレン',
    );
    expect(
      preferredName({'full': ' Eren Yeager ', 'userPreferred': ''}),
      'Eren Yeager',
    );
    expect(preferredName(null), '');
    expect(preferredName({'full': 3}), '');
  });
}
