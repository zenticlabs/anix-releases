import 'package:anix/core/config/app_language.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/app_locale_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_key_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'keeps the service session token in sync with the stored session',
    () async {
      final service = AniListGraphqlService();
      final repo = AuthRepository(
        graphqlService: service,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage('tok_saved'),
        ),
      );

      final session = await repo.loadSession();
      expect(session.isAuthenticated, isTrue);
      expect(service.hasSessionToken, isTrue);

      await repo.signOut();
      expect(service.hasSessionToken, isFalse);

      service.sessionToken = 'tok_again';
      await repo.enterAsGuest();
      expect(service.hasSessionToken, isFalse);
    },
  );

  test('a phone that cannot read the token opens signed out', () async {
    final keyStore = FakeKeyStore()
      ..main['anilist_access_token'] = 'tok'
      ..isBroken = true;
    final service = AniListGraphqlService();
    final repo = AuthRepository(
      graphqlService: service,
      storageService: AuthStorageService(),
    );
    expect((await repo.loadSession()).isAuthenticated, isFalse);
    expect(service.hasSessionToken, isFalse);

    await repo.enterAsGuest();
    expect((await repo.loadSession()).isGuest, isTrue);
    expect(keyStore.main, {'anilist_access_token': 'tok'});
  });

  group('the news of a version', () {
    AuthRepository fresh() => AuthRepository(
      graphqlService: AniListGraphqlService(),
      storageService: AuthStorageService(secureStorage: MemorySecureStorage()),
    );

    test('come once to who was already in', () async {
      const session = AuthSession(
        username: 'leo',
        accessToken: 'tok',
        hasCompletedAppearanceSetup: true,
      );
      final repo = fresh();
      expect(await repo.takeNews(session), isTrue);
      expect(await repo.takeNews(session), isFalse);
    });

    test('come to a guest too', () async {
      const session = AuthSession(username: '', isGuest: true);
      expect(await fresh().takeNews(session), isTrue);
    });

    test('never come to who arrives now, nor after signing in', () async {
      final repo = fresh();
      expect(await repo.takeNews(const AuthSession(username: '')), isFalse);
      const session = AuthSession(
        username: 'leo',
        accessToken: 'tok',
        hasCompletedAppearanceSetup: true,
      );
      expect(await repo.takeNews(session), isFalse);
    });
  });

  group('language', () {
    AuthRepository repo(AppLocaleService locale) => AuthRepository(
      graphqlService: AniListGraphqlService(),
      storageService: AuthStorageService(secureStorage: MemorySecureStorage()),
      localeService: locale,
    );

    test('without per-app language, the saved choice is used', () async {
      final locale = _FakeLocaleService(null);
      final r = repo(locale);
      expect(await r.loadLanguage(), AppLanguage.system);

      await r.saveLanguage(AppLanguage.spanish);
      expect(await r.loadLanguage(), AppLanguage.spanish);
      expect((await r.loadSession()).language, AppLanguage.spanish);
    });

    test('Android per-app language wins, so system changes show', () async {
      final locale = _FakeLocaleService(AppLanguage.english);
      final r = repo(locale);
      await r.saveLanguage(AppLanguage.portuguese);
      expect(locale.written, AppLanguage.portuguese);

      locale.platform = AppLanguage.spanish; // changed in Android settings
      expect(await r.loadLanguage(), AppLanguage.spanish);
    });
  });

  test('language tags map to the app languages', () {
    expect(AppLanguage.fromTag('pt-BR'), AppLanguage.portuguese);
    expect(AppLanguage.fromTag('es_419'), AppLanguage.spanish);
    expect(AppLanguage.fromTag('en'), AppLanguage.english);
    expect(AppLanguage.fromTag('fr-FR'), AppLanguage.system);
    expect(AppLanguage.fromTag(''), AppLanguage.system);
    expect(AppLanguage.fromTag(null), AppLanguage.system);
  });
}

class _FakeLocaleService extends AppLocaleService {
  _FakeLocaleService(this.platform);

  /// Null = no per-app language on this platform.
  AppLanguage? platform;
  AppLanguage? written;

  @override
  Future<AppLanguage?> read() async => platform;

  @override
  Future<bool> write(AppLanguage language) async {
    written = language;
    if (platform == null) return false;
    platform = language;
    return true;
  }
}
