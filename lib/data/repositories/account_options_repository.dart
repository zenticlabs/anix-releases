import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/queries/user_queries.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/utils/adult_titles.dart';

/// The AniList account settings (`AccountOptions`): read from `Viewer`,
/// saved with `UpdateUser`. Keeps whether adult titles are shown on the
/// device too, since catalogue reads need it before the settings are read.
class AccountOptionsRepository {
  AccountOptionsRepository({
    required AniListGraphqlService graphqlService,
    required this._storage,
    this.allowsAdult = !AppConfig.isPlayStore,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AuthStorageService _storage;

  /// False in a build that never shows adult titles, whatever the account
  /// asks for.
  final bool allowsAdult;

  bool _includeAdult = false;

  /// Whether adult titles are shown: only to an account that asked for them,
  /// never to a guest.
  bool get includeAdult => _includeAdult && _graphql.hasSessionToken;

  /// Reads the saved [includeAdult] (call at launch).
  Future<void> restore() async {
    _includeAdult = allowsAdult && await _storage.getShowAdultContent();
  }

  /// Forgets the account's choice: it was signed out or changed.
  Future<void> reset() async {
    _includeAdult = false;
    await _storage.saveShowAdultContent(false);
  }

  Future<AccountOptions> load({bool forceRefresh = false}) async {
    final data = await _graphql.query(
      UserQueries.accountOptionsQuery,
      cacheTtl: const Duration(minutes: 1),
      forceRefresh: forceRefresh,
    );
    return _parse(data['Viewer']);
  }

  /// Saves what differs between [current] and [next]; AniList's answer.
  Future<AccountOptions> update(
    AccountOptions current,
    AccountOptions next,
  ) async {
    final changes = current.changesTo(next);
    if (changes.isEmpty) return next;
    final data = await _graphql.query(
      UserQueries.updateAccountOptionsMutation,
      variables: changes,
    );
    _graphql.invalidateCache();
    return _parse(data['UpdateUser']);
  }

  Future<AccountOptions> _parse(Object? viewer) async {
    final options = AccountOptions.fromViewerJson(
      viewer is Map<String, dynamic> ? viewer : const {},
    );
    final shows = allowsAdult && options.displayAdultContent;
    if (shows != _includeAdult) {
      _includeAdult = shows;
      await _storage.saveShowAdultContent(_includeAdult);
    }
    return options;
  }
}

/// Without the repository (null), adult titles are left out.
extension VisibleTitles on AccountOptionsRepository? {
  bool get showsAdult => this?.includeAdult ?? false;

  /// An AniList answer with only the titles the account may see. Every read
  /// with titles goes through it, except the user's own lists.
  Map<String, dynamic> visible(Map<String, dynamic> data) =>
      showsAdult ? data : withoutAdultTitles(data);

  /// An answer about titles the user tracks: adult ones stay, but lose their
  /// art and synopsis in a build that never shows them.
  Map<String, dynamic> tracked(Map<String, dynamic> data) =>
      this?.allowsAdult ?? !AppConfig.isPlayStore
      ? data
      : withoutAdultArt(data);
}
