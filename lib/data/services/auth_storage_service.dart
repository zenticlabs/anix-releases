import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthStorageService {
  AuthStorageService({
    this._secureStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    ),
    this._spareStorage = const FlutterSecureStorage(
      aOptions: AndroidOptions(storageNamespace: 'anix_session'),
    ),
  });

  static const _shareCardSuriKey = 'share_card_suri';
  static const _tokenKey = 'anilist_access_token';
  static const _isTokenSpareKey = 'anix_token_in_spare_storage';
  static const _usernameKey = 'anilist_username';
  static const _userIdKey = 'anilist_user_id';
  static const _guestModeKey = 'anix_guest_mode';
  static const _lastTabIndexKey = 'anix_last_tab_index';
  static const _socialPageKey = 'anix_social_page';
  static const _forumKeyKey = 'anix_forum_key';
  static const _forumTeamKeyKey = 'anix_forum_team_key';
  static const _forumTermsKey = 'anix_forum_terms_accepted';
  static const _dynamicCoverKey = 'anix_dynamic_cover_theme';
  static const _scoreStyleNameKey = 'anix_score_style_v2';
  static const _navStyleKey = 'anix_nav_style';
  static const _languageKey = 'anix_app_language';
  static const _appearanceSetupCompletedKey = 'anix_appearance_setup_completed';
  static const _seenNewsKey = 'anix_seen_news';
  static const _seenAnnouncementKey = 'anix_seen_announcement';
  static const _forumGuideSeenKey = 'anix_forum_guide_seen';
  static const _recentSearchesKey = 'anix_recent_searches';
  static const _listViewModeKey = 'anix_list_view_mode';
  static const _listDefaultSortsKey = 'anix_list_default_sorts';
  static const _showAdultContentKey = 'anix_show_adult_content';
  static const _scoreFormatKey = 'anix_score_format';
  static const _openedSeriesKey = 'anix_opened_series';
  static const _keptWatchingKey = 'anix_kept_watching';
  static const _listMomentsKey = 'anix_list_moments';
  static const _watchingSeenKey = 'anix_watching_seen';
  static const _pinnedFriendsKey = 'anix_pinned_friends';
  static const _watchingRotationKey = 'anix_watching_rotation';
  static const _termsAcceptedKey = 'anix_terms_accepted';

  /// The token and the forum's keys. When Android's key store fails, by
  /// default the package erases everything in it; here it stays, because the
  /// failure may pass and nobody can give a forum key back.
  final FlutterSecureStorage _secureStorage;

  /// Where the token goes while the phone can't open [_secureStorage], with a
  /// key of its own in the key store. It may be erased: signing in fills it.
  /// Its name is also in the backup rules (`android/app/src/main/res/xml/`).
  final FlutterSecureStorage _spareStorage;
  Future<SharedPreferences>? _prefsFuture;

  Future<SharedPreferences> get _prefs =>
      _prefsFuture ??= SharedPreferences.getInstance();

  /// Android's key store can fail once and work right after.
  Future<T> _twice<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (_) {
      return action();
    }
  }

  /// Null also when the phone can't read it: signed out for now, with the
  /// token kept for the next time the app opens.
  Future<String?> getToken() async {
    try {
      final isSpare = (await _prefs).getBool(_isTokenSpareKey) ?? false;
      final storage = isSpare ? _spareStorage : _secureStorage;
      return await _twice(() => storage.read(key: _tokenKey));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveToken(String token) async {
    try {
      await _writeToken(token.trim());
    } catch (_) {
      throw const AniListException(AniListErrorCode.secureStorageFailed);
    }
  }

  /// Keeps [token], or forgets it when null. Signing in and out must work on a
  /// phone that lost the key of [_secureStorage], which then refuses even to
  /// delete.
  Future<void> _writeToken(String? token) async {
    final prefs = await _prefs;
    try {
      await _twice(() => _secureStorage.write(key: _tokenKey, value: token));
    } catch (_) {
      await _twice(() => _spareStorage.write(key: _tokenKey, value: token));
      await prefs.setBool(_isTokenSpareKey, true);
      return;
    }
    if (!prefs.containsKey(_isTokenSpareKey)) return;
    await prefs.remove(_isTokenSpareKey);
    try {
      await _spareStorage.delete(key: _tokenKey);
    } catch (_) {
      // No longer read.
    }
  }

  Future<String?> getUsername() async {
    final prefs = await _prefs;
    return prefs.getString(_usernameKey);
  }

  Future<void> saveUsername(String? username) async {
    final prefs = await _prefs;
    if (username == null || username.trim().isEmpty) {
      await prefs.remove(_usernameKey);
    } else {
      await prefs.setString(_usernameKey, username.trim());
    }
  }

  Future<int?> getUserId() async {
    final prefs = await _prefs;
    return prefs.getInt(_userIdKey);
  }

  Future<void> saveUserId(int? userId) async {
    final prefs = await _prefs;
    if (userId == null || userId <= 0) {
      await prefs.remove(_userIdKey);
    } else {
      await prefs.setInt(_userIdKey, userId);
    }
  }

  Future<bool> getUseDynamicCoverTheme() async {
    final prefs = await _prefs;
    return prefs.getBool(_dynamicCoverKey) ?? true;
  }

  Future<void> saveUseDynamicCoverTheme(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_dynamicCoverKey, value);
  }

  /// The chosen app language code ('en', 'pt', 'es'), or null for the
  /// device's language.
  Future<String?> getLanguageCode() async {
    final prefs = await _prefs;
    return prefs.getString(_languageKey);
  }

  Future<void> saveLanguageCode(String? code) async {
    final prefs = await _prefs;
    if (code == null) {
      await prefs.remove(_languageKey);
    } else {
      await prefs.setString(_languageKey, code);
    }
  }

  Future<String?> getScoreStyleName() async {
    final prefs = await _prefs;
    return prefs.getString(_scoreStyleNameKey);
  }

  Future<void> saveScoreStyleName(String name) async {
    final prefs = await _prefs;
    await prefs.setString(_scoreStyleNameKey, name);
  }

  Future<String?> getNavStyleName() async =>
      (await _prefs).getString(_navStyleKey);

  Future<void> saveNavStyleName(String name) async {
    await (await _prefs).setString(_navStyleKey, name);
  }

  /// The last `AppConfig.news` this phone is done with.
  Future<String?> getSeenNews() async => (await _prefs).getString(_seenNewsKey);

  Future<void> saveSeenNews(String news) async =>
      (await _prefs).setString(_seenNewsKey, news);

  Future<bool> getAppearanceSetupCompleted() async {
    final prefs = await _prefs;
    return prefs.getBool(_appearanceSetupCompletedKey) ?? false;
  }

  Future<void> saveAppearanceSetupCompleted(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_appearanceSetupCompletedKey, value);
  }

  Future<bool> getGuestMode() async {
    final prefs = await _prefs;
    return prefs.getBool(_guestModeKey) ?? false;
  }

  Future<void> saveGuestMode(bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(_guestModeKey, value);
  }

  Future<int?> getLastTabIndex() async {
    final prefs = await _prefs;
    return prefs.getInt(_lastTabIndexKey);
  }

  Future<void> saveLastTabIndex(int index) async {
    await (await _prefs).setInt(_lastTabIndexKey, index);
  }

  /// The page the Feed tab was left on.
  Future<String?> getSocialPage() async =>
      (await _prefs).getString(_socialPageKey);

  Future<void> saveSocialPage(String name) async {
    await (await _prefs).setString(_socialPageKey, name);
  }

  /// Forgets what the previous account left behind: the tab it was on and the
  /// copies of its AniList settings.
  Future<void> clearAccountPreferences() async {
    final prefs = await _prefs;
    await prefs.remove(_lastTabIndexKey);
    await prefs.remove(_showAdultContentKey);
    await prefs.remove(_scoreFormatKey);
  }

  Future<List<String>> getRecentSearches() async {
    final prefs = await _prefs;
    return prefs.getStringList(_recentSearchesKey) ?? const [];
  }

  Future<void> saveRecentSearches(List<String> queries) async {
    final prefs = await _prefs;
    if (queries.isEmpty) {
      await prefs.remove(_recentSearchesKey);
    } else {
      await prefs.setStringList(_recentSearchesKey, queries);
    }
  }

  Future<String?> getListViewMode() async =>
      (await _prefs).getString(_listViewModeKey);

  Future<void> saveListViewMode(String name) async {
    await (await _prefs).setString(_listViewModeKey, name);
  }

  /// Each list's default order as `status:order` pairs.
  Future<List<String>> getListDefaultSorts() async =>
      (await _prefs).getStringList(_listDefaultSortsKey) ?? const [];

  Future<void> saveListDefaultSorts(List<String> pairs) async {
    await (await _prefs).setStringList(_listDefaultSortsKey, pairs);
  }

  /// The account's AniList scoring system, for the scores shown at launch.
  Future<String?> getScoreFormat() async =>
      (await _prefs).getString(_scoreFormatKey);

  Future<void> saveScoreFormat(String format) async {
    await (await _prefs).setString(_scoreFormatKey, format);
  }

  /// Whether the account shows adult titles (mirrors its AniList setting).
  Future<bool> getShowAdultContent() async =>
      (await _prefs).getBool(_showAdultContentKey) ?? false;

  Future<void> saveShowAdultContent(bool value) async {
    await (await _prefs).setBool(_showAdultContentKey, value);
  }

  Future<List<String>> getOpenedSeries() async =>
      (await _prefs).getStringList(_openedSeriesKey) ?? const [];

  Future<void> saveOpenedSeries(List<String> ids) async {
    await (await _prefs).setStringList(_openedSeriesKey, ids);
  }

  Future<List<String>> getKeptWatching() async =>
      (await _prefs).getStringList(_keptWatchingKey) ?? const [];

  Future<void> saveKeptWatching(List<String> ids) async {
    await (await _prefs).setStringList(_keptWatchingKey, ids);
  }

  Future<List<String>> getListMoments() async =>
      (await _prefs).getStringList(_listMomentsKey) ?? const [];

  Future<void> saveListMoments(List<String> pairs) async {
    await (await _prefs).setStringList(_listMomentsKey, pairs);
  }

  /// The look last picked for a shared picture ([kind]: "duo", "year").
  Future<String?> getShareCardStyle(String kind) async =>
      (await _prefs).getString('share_card_style_$kind');

  Future<void> saveShareCardStyle(String kind, String style) async {
    await (await _prefs).setString('share_card_style_$kind', style);
  }

  /// Whether Suri is on the shared pictures that can have her: only if
  /// the user asks.
  Future<bool> getShareCardSuri() async =>
      (await _prefs).getBool(_shareCardSuriKey) ?? false;

  Future<void> saveShareCardSuri(bool isShown) async {
    await (await _prefs).setBool(_shareCardSuriKey, isShown);
  }

  /// The Feed's "watching now" row of [userId]: the updates already shown in
  /// front and the turn of the others.
  Future<({List<String> seen, List<String> rotation})> getWatchingRow(
    int userId,
  ) async {
    final prefs = await _prefs;
    return (
      seen: prefs.getStringList('${_watchingSeenKey}_$userId') ?? const [],
      rotation:
          prefs.getStringList('${_watchingRotationKey}_$userId') ?? const [],
    );
  }

  Future<void> saveWatchingRow(
    int userId, {
    required List<String> seen,
    required List<String> rotation,
  }) async {
    final prefs = await _prefs;
    await prefs.setStringList('${_watchingSeenKey}_$userId', seen);
    await prefs.setStringList('${_watchingRotationKey}_$userId', rotation);
  }

  /// The friends [userId] keeps in front in the Feed, each one as JSON.
  Future<List<String>> getPinnedFriends(int userId) async =>
      (await _prefs).getStringList('${_pinnedFriendsKey}_$userId') ?? const [];

  Future<void> savePinnedFriends(int userId, List<String> friends) async {
    await (await _prefs).setStringList('${_pinnedFriendsKey}_$userId', friends);
  }

  /// Whether [userId] accepted the posting terms; kept when signing out, for
  /// when the account is back.
  Future<bool> getTermsAccepted(int userId) =>
      _acceptedCurrent('${_termsAcceptedKey}_$userId', AppConfig.termsVersion);

  Future<void> saveTermsAccepted(int userId) async {
    await (await _prefs).setInt(
      '${_termsAcceptedKey}_$userId',
      AppConfig.termsVersion,
    );
  }

  /// The key that opens what [userId] wrote in AniX's forum with this phone;
  /// kept when signing out, for when the account is back. Throws when the
  /// phone can't read it, which is not the same as having none.
  Future<String?> getForumKey(int userId) =>
      _twice(() => _secureStorage.read(key: '${_forumKeyKey}_$userId'));

  Future<void> saveForumKey(int userId, String? value) => value == null
      ? _secureStorage.delete(key: '${_forumKeyKey}_$userId')
      : _secureStorage.write(key: '${_forumKeyKey}_$userId', value: value);

  /// The key with which this phone speaks for AniX in its forum, only while
  /// [userId] is signed in; null on everyone else's.
  Future<String?> getForumTeamKey(int userId) =>
      _twice(() => _secureStorage.read(key: '${_forumTeamKeyKey}_$userId'));

  Future<void> saveForumTeamKey(int userId, String? value) => value == null
      ? _secureStorage.delete(key: '${_forumTeamKeyKey}_$userId')
      : _secureStorage.write(key: '${_forumTeamKeyKey}_$userId', value: value);

  /// The newest of AniX's announcements seen in the app.
  Future<int> getSeenAnnouncement() async =>
      (await _prefs).getInt(_seenAnnouncementKey) ?? 0;

  Future<void> saveSeenAnnouncement(int id) async =>
      (await _prefs).setInt(_seenAnnouncementKey, id);

  /// Whether this phone already explained AniX's forum.
  Future<bool> getForumGuideSeen() async =>
      (await _prefs).getBool(_forumGuideSeenKey) ?? false;

  Future<void> saveForumGuideSeen() async =>
      (await _prefs).setBool(_forumGuideSeenKey, true);

  /// Whether [userId] accepted what AniX's forum keeps.
  Future<bool> getAniXForumTermsAccepted(int userId) => _acceptedCurrent(
    '${_forumTermsKey}_$userId',
    AppConfig.aniXForumTermsVersion,
  );

  Future<void> saveAniXForumTermsAccepted(int userId) async {
    await (await _prefs).setInt(
      '${_forumTermsKey}_$userId',
      AppConfig.aniXForumTermsVersion,
    );
  }

  /// Whether what was accepted under [key] is still the current [version].
  /// Older apps only kept that the first one was: `true`.
  Future<bool> _acceptedCurrent(String key, int version) async =>
      switch ((await _prefs).get(key)) {
        final int accepted => accepted >= version,
        true => version == 1,
        _ => false,
      };

  Future<void> clearAllSession() async {
    try {
      await _writeToken(null);
    } catch (_) {
      throw const AniListException(AniListErrorCode.signOutFailed);
    }
    final prefs = await _prefs;
    await prefs.remove(_usernameKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_guestModeKey);
    await prefs.remove(_recentSearchesKey);
    await clearAccountPreferences();
  }
}
