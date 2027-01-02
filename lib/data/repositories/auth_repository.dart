import 'dart:async';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/core/config/app_language.dart';
import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/core/theme/app_score_style.dart';
import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/app_locale_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/user_profile.dart';

class AuthSession {
  const AuthSession({
    required this.username,
    this.userId,
    this.accessToken,
    this.isGuest = false,
    this.lastTabIndex,
    this.useDynamicCoverTheme = true,
    this.scoreStyle = AppScoreStyle.minimal,
    this.navStyle = AppNavStyle.floating,
    this.hasCompletedAppearanceSetup = false,
    this.language = AppLanguage.system,
    this.scoreFormat,
  });

  final String username;
  final int? userId;
  final String? accessToken;
  final bool isGuest;
  final int? lastTabIndex;
  final bool useDynamicCoverTheme;
  final AppScoreStyle scoreStyle;
  final AppNavStyle navStyle;
  final bool hasCompletedAppearanceSetup;
  final AppLanguage language;

  /// The account's AniList scoring system as last read; null until it is.
  final String? scoreFormat;

  bool get isAuthenticated => accessToken != null && accessToken!.isNotEmpty;
  bool get hasUser => username.trim().isNotEmpty;
  bool get canEnterApp => isAuthenticated || isGuest;

  /// Whether [user] is the signed-in account: by id when known, else by name.
  bool isViewer(SocialUserSummary user) =>
      isAuthenticated && user.isUser(id: userId, name: username);

  AuthSession copyWith({
    String? username,
    int? userId,
    String? accessToken,
    bool? isGuest,
    int? lastTabIndex,
    bool? useDynamicCoverTheme,
    AppScoreStyle? scoreStyle,
    AppNavStyle? navStyle,
    bool? hasCompletedAppearanceSetup,
    AppLanguage? language,
  }) {
    return AuthSession(
      username: username ?? this.username,
      userId: userId ?? this.userId,
      accessToken: accessToken ?? this.accessToken,
      isGuest: isGuest ?? this.isGuest,
      lastTabIndex: lastTabIndex ?? this.lastTabIndex,
      useDynamicCoverTheme: useDynamicCoverTheme ?? this.useDynamicCoverTheme,
      scoreStyle: scoreStyle ?? this.scoreStyle,
      navStyle: navStyle ?? this.navStyle,
      hasCompletedAppearanceSetup:
          hasCompletedAppearanceSetup ?? this.hasCompletedAppearanceSetup,
      language: language ?? this.language,
      scoreFormat: scoreFormat,
    );
  }
}

class AuthRepository {
  AuthRepository({
    required AniListGraphqlService graphqlService,
    required AuthStorageService storageService,
    AppLocaleService localeService = const AppLocaleService(),
    this._accountOptions,
  }) : _graphql = graphqlService,
       _storage = storageService,
       _locale = localeService;

  final AniListGraphqlService _graphql;
  final AuthStorageService _storage;
  final AppLocaleService _locale;

  /// Forgotten whenever the account changes.
  final AccountOptionsRepository? _accountOptions;

  Future<AuthSession> loadSession() async {
    final results = await Future.wait<Object?>([
      _storage.getToken(),
      _storage.getUsername(),
      _storage.getUserId(),
      _storage.getGuestMode(),
      _storage.getLastTabIndex(),
      _storage.getUseDynamicCoverTheme(),
      _storage.getScoreStyleName(),
      _storage.getAppearanceSetupCompleted(),
      loadLanguage(),
      _storage.getScoreFormat(),
      _accountOptions?.restore() ?? Future.value(),
      _storage.getNavStyleName(),
    ]);

    final token = results[0] as String?;
    final username = (results[1] as String?) ?? '';
    final userId = results[2] as int?;
    final isGuest = results[3] as bool;
    final lastTabIndex = results[4] as int?;
    final useDynamic = results[5] as bool;
    final savedScoreStyleName = results[6] as String?;
    final hasCompletedAppearanceSetup = results[7] as bool;
    final language = results[8] as AppLanguage;
    final scoreFormat = results[9] as String?;

    final resolvedScoreStyle = AppScoreStyle.values.firstWhere(
      (style) => style.name == savedScoreStyleName,
      orElse: () => AppScoreStyle.minimal,
    );
    _graphql.sessionToken = token;

    return AuthSession(
      username: username,
      userId: userId,
      accessToken: token,
      isGuest: isGuest && (token == null || token.isEmpty),
      lastTabIndex: lastTabIndex,
      useDynamicCoverTheme: useDynamic,
      scoreStyle: resolvedScoreStyle,
      navStyle:
          AppNavStyle.values.asNameMap()[results[11]] ?? AppNavStyle.floating,
      hasCompletedAppearanceSetup: hasCompletedAppearanceSetup,
      language: language,
      scoreFormat: scoreFormat,
    );
  }

  /// The app language: Android's per-app setting where it exists (so a
  /// change made in the system settings shows here), else the saved choice.
  Future<AppLanguage> loadLanguage() async {
    final platform = await _locale.read();
    if (platform != null) return platform;
    return AppLanguage.fromTag(await _storage.getLanguageCode());
  }

  Future<void> saveLanguage(AppLanguage language) async {
    await _storage.saveLanguageCode(language.code);
    await _locale.write(language);
  }

  /// Validates an OAuth Bearer token by calling AniList's `Viewer` query.
  Future<UserProfile> signInWithToken(String token) async {
    final cleaned = token.trim();
    if (cleaned.isEmpty) {
      throw const AniListException(AniListErrorCode.invalidToken);
    }
    final data = await _graphql.query(
      UserQueries.viewerQuery,
      accessToken: cleaned,
    );
    final rawViewer = data['Viewer'];
    if (rawViewer is! Map<String, dynamic>) {
      throw const AniListException(AniListErrorCode.tokenAuthFailed);
    }
    final viewer = rawViewer;
    final viewerName = (viewer['name'] as String?)?.trim() ?? '';
    if (viewerName.isEmpty) {
      throw const AniListException(AniListErrorCode.invalidAccount);
    }
    final profile = UserProfile.fromJson(viewer);
    await _storage.saveToken(cleaned);
    await _storage.saveUsername(profile.name);
    await _storage.saveUserId(profile.id);
    await _storage.saveGuestMode(false);
    await _storage.clearAccountPreferences();
    await _accountOptions?.reset();
    _graphql
      ..sessionToken = cleaned
      ..invalidateCache();
    unawaited(_graphql.clearSaved());
    return profile;
  }

  /// Enters the app in guest mode without an AniList account.
  Future<void> enterAsGuest() async {
    await _storage.clearAllSession();
    await _accountOptions?.reset();
    await _storage.saveGuestMode(true);
    _graphql
      ..sessionToken = null
      ..invalidateCache();
    unawaited(_graphql.clearSaved());
  }

  Future<void> saveUseDynamicCoverTheme(bool value) =>
      _storage.saveUseDynamicCoverTheme(value);

  Future<void> saveScoreFormat(String format) =>
      _storage.saveScoreFormat(format);

  Future<void> saveScoreStyle(AppScoreStyle style) =>
      _storage.saveScoreStyleName(style.name);

  Future<void> saveNavStyle(AppNavStyle style) =>
      _storage.saveNavStyleName(style.name);

  /// Whether to show this version's news, which happens once. Only to who was
  /// already in the app when it opened: for who arrives, all of it is new.
  Future<bool> takeNews(AuthSession session) async {
    const news = AppConfig.news;
    try {
      if (news.isEmpty || await _storage.getSeenNews() == news) return false;
      await _storage.saveSeenNews(news);
    } catch (_) {
      // Not worth an error, nor the risk of coming back every time.
      return false;
    }
    return session.isGuest ||
        (session.isAuthenticated && session.hasCompletedAppearanceSetup);
  }

  Future<void> saveAppearanceSetupCompleted(bool value) =>
      _storage.saveAppearanceSetupCompleted(value);

  /// Whether the account accepted the posting terms, asked before its first
  /// post.
  Future<bool> postingTermsAccepted() async =>
      _storage.getTermsAccepted(await _storage.getUserId() ?? 0);

  Future<void> acceptPostingTerms() async =>
      _storage.saveTermsAccepted(await _storage.getUserId() ?? 0);

  Future<void> saveLastTabIndex(int index) => _storage.saveLastTabIndex(index);

  /// Forgets every answer AniList gave, cached or saved: an account
  /// setting changed what it answers with.
  Future<void> resetAccountData() async {
    _graphql.resetCache();
    await _graphql.clearSaved();
  }

  Future<void> signOut() async {
    await _storage.clearAllSession();
    await _accountOptions?.reset();
    _graphql
      ..sessionToken = null
      ..invalidateCache();
    unawaited(_graphql.clearSaved());
  }
}
