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
}
