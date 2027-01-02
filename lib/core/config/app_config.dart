/// Application-wide constants for AniX for AniList.
class AppConfig {
  AppConfig._();

  static const String appName = 'AniX';
  static const String appFullTitle = 'AniX for AniList';

  static const String aniListClientId = '59351';
  static const String aniListRedirectUri = 'anix://oauth/callback';

  static Uri get aniListAuthorizeUri => Uri.parse(
    'https://anilist.co/api/v2/oauth/authorize'
    '?client_id=$aniListClientId&response_type=token',
  );

  /// Where a new AniList account is made.
  static const String aniListSignUpUrl = 'https://anilist.co/signup';

  /// AniList's own list importer: it reads MyAnimeList export XML on its
  /// servers, far faster than importing through the rate-limited API.
  static const String aniListImportUrl = 'https://anilist.co/settings/import';

  /// AniList's account settings: the only place to change the avatar and
  /// banner (the API has no upload).
  static const String aniListSettingsUrl = 'https://anilist.co/settings';

  /// Public GitHub repository ("owner/name") whose releases hold the APKs
  /// that installs from outside a store update to (tool/release/publish.sh).
  static const String updateRepository = 'zenticlabs/anix-releases';

  /// The newest release's manifest (`AppUpdate`).
  static String get updateManifestUrl =>
      'https://github.com/$updateRepository/releases/latest/download/latest.json';

  /// Sentry project key (public by design: it only lets the app send
  /// reports); empty turns crash reporting off.
  static const String sentryDsn =
      'https://6db9eb5b3ab8d08cd6be41911a2d6ca8@o4512601066700800.ingest.de.sentry.io/4512601079349328';

  /// Whether this is the Google Play build (`--flavor play`). It leaves out
  /// what Play forbids: updating itself, reading MyAnimeList pages and
  /// showing adult titles.
  static const bool isPlayStore =
      String.fromEnvironment('FLUTTER_APP_FLAVOR') == 'play';

  /// Where anyone can ask about the app or its privacy.
  static const String contactUrl =
      'https://github.com/$updateRepository/issues';

  /// The server of AniX's own forum, given when building with
  /// `--dart-define=ANIX_FORUM_URL=…` (`tool/release/build.sh` does it for what
  /// goes out to people). Without it the app has only AniList's forum.
  static const String aniXForumUrl = String.fromEnvironment('ANIX_FORUM_URL');

  /// The version of the terms (`assets/legal/terms_*.md`) accepted before
  /// posting on AniList, and before writing in AniX's own forum. Raise one when
  /// what people agree to there changes: they are asked again.
  static const int termsVersion = 1;
  static const int aniXForumTermsVersion = 1;

  /// Where the QR that lets a phone moderate that forum leads; its code comes
  /// after a "#". In `AndroidManifest.xml` too.
  static const String aniXPairingUri = 'anix://forum/pair';

  /// The version whose news (`NewsView`) this one shows, once, to who already
  /// used the app; empty when it has none. `tool/release/publish.sh` refuses a
  /// version with the news of another.
  static const String news = '1.0.0-beta.13';

  /// For testing: shows the appearance setup on every launch instead of once
  /// after the first sign-in. Must be false in a release.
  static const bool forceAppearanceSetupOnLaunch = false;
}
