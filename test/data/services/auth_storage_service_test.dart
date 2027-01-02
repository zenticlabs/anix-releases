import 'dart:io';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_key_store.dart';

Matcher _fails(AniListErrorCode code) =>
    throwsA(isA<AniListException>().having((e) => e.code, 'code', code));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group("the phone's key store", () {
    const tokenKey = 'anilist_access_token';
    const forumKey = 'anix_forum_key_7';
    late FakeKeyStore keyStore;
    setUp(() {
      keyStore = FakeKeyStore()
        ..main.addAll({tokenKey: 'tok', forumKey: 'mine'});
    });

    test('gives back what was saved', () async {
      final storage = AuthStorageService();
      expect(await storage.getToken(), 'tok');
      expect(await storage.getForumKey(7), 'mine');
      expect(await storage.getForumKey(8), isNull);
      await storage.saveToken(' new ');
      expect(await storage.getToken(), 'new');
      expect(keyStore.others, isEmpty, reason: 'the spare one is not opened');
    });

    test('failing once loses nothing', () async {
      final storage = AuthStorageService();
      keyStore.failures = 1;
      expect(await storage.getToken(), 'tok');
      keyStore.failures = 1;
      expect(await storage.getForumKey(7), 'mine');
      expect(keyStore.main, {tokenKey: 'tok', forumKey: 'mine'});
    });

    test('failing for long signs out and erases nothing', () async {
      keyStore.isBroken = true;
      final storage = AuthStorageService();
      expect(await storage.getToken(), isNull);
      await expectLater(storage.getForumKey(7), throwsException);
      expect(keyStore.main, {tokenKey: 'tok', forumKey: 'mine'});

      keyStore.isBroken = false;
      expect(await AuthStorageService().getToken(), 'tok');
    });

    test('broken, still lets the person sign in and out', () async {
      keyStore.isBroken = true;
      await AuthStorageService().saveToken('new');
      expect(await AuthStorageService().getToken(), 'new');
      expect(keyStore.main[forumKey], 'mine');

      await AuthStorageService().clearAllSession();
      expect(await AuthStorageService().getToken(), isNull);
      keyStore.isBroken = false;
      expect(
        await AuthStorageService().getToken(),
        isNull,
        reason: 'the token that could not be deleted is not read again',
      );

      await AuthStorageService().saveToken('newer');
      expect(await AuthStorageService().getToken(), 'newer');
      expect(keyStore.main, {tokenKey: 'newer', forumKey: 'mine'});
      expect(keyStore.others.values.single, isEmpty);
    });

    test('with no storage left, says so', () async {
      keyStore
        ..isBroken = true
        ..allBroken = true;
      final storage = AuthStorageService();
      await expectLater(
        storage.saveToken('new'),
        _fails(AniListErrorCode.secureStorageFailed),
      );
      await expectLater(
        storage.clearAllSession(),
        _fails(AniListErrorCode.signOutFailed),
      );
    });

    test('has nothing of its own in the backups', () async {
      keyStore.isBroken = true;
      await AuthStorageService().saveToken('new');
      for (final (file, copies) in [
        ('backup_rules', 1),
        ('data_extraction_rules', 2),
      ]) {
        final rules = File(
          'android/app/src/main/res/xml/$file.xml',
        ).readAsStringSync();
        final spare = keyStore.others.keys.single;
        for (final name in [
          'FlutterSecureStorage',
          'FlutterSecureKeyStorage',
          'FlutterSecureStorageConfiguration:FlutterSecureStorage',
          spare,
          'FlutterSecureKeyStorage:$spare',
          'FlutterSecureStorageConfiguration:$spare',
        ]) {
          expect('path="$name.xml"'.allMatches(rules), hasLength(copies));
        }
      }
    });
  });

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
