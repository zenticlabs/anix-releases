import 'package:anix/data/services/pairing_link_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('takes the code only from the link of a QR', () {
    final code = 'aB3_-' * 8 + 'xyz';
    String? codeOf(String link) => PairingLinkService.codeOf(Uri.parse(link));
    expect(codeOf('anix://forum/pair#$code'), code);
    for (final link in [
      'anix://forum/pair#short',
      'anix://forum/pair#$code!',
      'anix://forum/pair?code=$code',
      'anix://forum/other#$code',
      'anix://oauth/callback#$code',
      'https://forum/pair#$code',
    ]) {
      expect(codeOf(link), isNull, reason: link);
    }
  });
}
