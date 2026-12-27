import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'AuthStorageService.saveToken throws AniListException on write failure',
    () async {
      final storage = AuthStorageService(
        secureStorage: const ThrowingSecureStorage(),
      );
      await expectLater(
        storage.saveToken('abc123'),
        throwsA(isA<AniListException>()),
      );
    },
  );

  test(
    'terms accepted before versions existed count as the first one',
    () async {
      SharedPreferences.setMockInitialValues({'anix_terms_accepted_7': true});
      final storage = AuthStorageService();
      expect(await storage.getTermsAccepted(7), AppConfig.termsVersion == 1);
      expect(await storage.getTermsAccepted(8), isFalse);
      await storage.saveTermsAccepted(7);
      await storage.saveTermsAccepted(8);
      expect(await storage.getTermsAccepted(7), isTrue);
      expect(await storage.getTermsAccepted(8), isTrue);
    },
  );

  test('an older version of the terms is asked again', () async {
    SharedPreferences.setMockInitialValues({
      'anix_terms_accepted_7': AppConfig.termsVersion - 1,
    });
    expect(await AuthStorageService().getTermsAccepted(7), isFalse);
  });
}
