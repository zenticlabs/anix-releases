import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// How the MAL lists get into AniList: AniList's own site importer (XML
/// files, no per-minute limit) or the app's API import.
enum MalImportPath { site, app }

class ImportMalViewModel extends ChangeNotifier with SafeChangeNotifier {
  ImportMalViewModel({
    required this._importRepository,
    required this._authViewModel,
    this.readsProfiles = !AppConfig.isPlayStore,
  }) : _selectedTab = readsProfiles ? 0 : 1;

  final MalImportRepository _importRepository;
  final AuthViewModel _authViewModel;

  /// Whether a MyAnimeList username can be imported; otherwise only an XML
  /// file: MyAnimeList's terms forbid reading its pages.
  final bool readsProfiles;

  int _selectedTab; // 0: MAL profile, 1: XML file
  /// The signed-in AniList account the import writes to.
  String get anilistUsername => _authViewModel.session.username;

  int get selectedTab => _selectedTab;

  bool _isLoadingSource = false;
  bool get isLoadingSource => _isLoadingSource;

  MalImportStep? _sourceStatus;
  MalImportStep? get sourceStatus => _sourceStatus;

  Object? _error;
  Object? get error => _error;

  MalProfilePreview? _profilePreview;
  MalProfilePreview? get profilePreview => _profilePreview;

  MalXmlParseResult? _xmlPreview;
  MalXmlParseResult? get xmlPreview => _xmlPreview;

  String? _xmlFileName;
  String? get xmlFileName => _xmlFileName;

  bool _overwriteExisting = false;
  bool get overwriteExisting => _overwriteExisting;

  bool _useFallbackDates = true;
  bool get useFallbackDates => _useFallbackDates;

  bool _isImporting = false;
  bool get isImporting => _isImporting;

  MalImportProgress? _progress;
  MalImportProgress? get progress => _progress;

  MalImportSummary? _summary;
  MalImportSummary? get summary => _summary;

  bool _didImportAnything = false;
  bool get didImportAnything => _didImportAnything;

  bool _cancelled = false;
  int _sourceRequestId = 0;

  void setTab(int tab) {
    if (_isImporting || !readsProfiles || _selectedTab == tab) return;
    _selectedTab = tab.clamp(0, 1);
    _error = null;
    notifyListeners();
  }

  void setOverwriteExisting(bool value) {
    if (_isImporting || _overwriteExisting == value) return;
    _overwriteExisting = value;
    notifyListeners();
  }

  void setUseFallbackDates(bool value) {
    if (_isImporting || _useFallbackDates == value) return;
    _useFallbackDates = value;
    notifyListeners();
  }

  void toggleFavorite(int index, bool selected) {
    final preview = _profilePreview;
    if (_isImporting || preview == null) return;
    if (index < 0 || index >= preview.favorites.length) return;
    final target = preview.favorites[index];
    if (!target.isMatched || target.alreadyFavorited) return;

    final updated = List<MalFavoriteItem>.of(preview.favorites);
    updated[index] = target.copyWith(selected: selected);
    _profilePreview = MalProfilePreview(
      username: preview.username,
      animeEntries: preview.animeEntries,
      mangaEntries: preview.mangaEntries,
      favorites: updated,
      animeUnavailable: preview.animeUnavailable,
      mangaUnavailable: preview.mangaUnavailable,
      favoritesError: preview.favoritesError,
    );
    notifyListeners();
  }

  int get matchedNewFavoritesCount {
    final preview = _profilePreview;
    if (preview == null) return 0;
    return preview.favorites
        .where((f) => f.isMatched && !f.alreadyFavorited)
        .length;
  }

  int get selectedNewFavoritesCount {
    final preview = _profilePreview;
    if (preview == null) return 0;
    return preview.favorites
        .where((f) => f.selected && f.isMatched && !f.alreadyFavorited)
        .length;
  }

  /// What the API import would send: list entries only when the list is
  /// small enough ([listNeedsSite] is false), plus the selected favourites.
  int get pendingImportCount {
    if (_selectedTab == 0) {
      final preview = _profilePreview;
      if (preview == null) return 0;
      final listCount = importPath == MalImportPath.app
          ? preview.animeEntries.length + preview.mangaEntries.length
          : 0;
      return listCount + selectedNewFavoritesCount;
    } else {
      return listNeedsSite ? 0 : _xmlPreview?.totalCount ?? 0;
    }
  }

  /// Largest list the app imports through the API. AniList's per-minute
  /// limit makes bigger ones take many minutes (~26 entries a minute while
  /// AniList is degraded), so those go through AniList's own site importer;
  /// favourites always import here.
  static const int apiListImportLimit = 60;

  /// Loaded MAL list entries of [type] (empty before a profile is loaded).
  int siteExportCount(MediaType type) {
    final preview = _profilePreview;
    if (preview == null) return 0;
    return type == MediaType.anime
        ? preview.animeEntries.length
        : preview.mangaEntries.length;
  }

  /// Anime + manga entries of the current source (profile or XML file).
  int get listCount => _selectedTab == 0
      ? siteExportCount(MediaType.anime) + siteExportCount(MediaType.manga)
      : _xmlPreview?.totalCount ?? 0;

  /// The list is too big for the API import: only the site importer takes it.
  bool get listNeedsSite => listCount > apiListImportLimit;

  /// The loaded MAL list of [type] as a MyAnimeList export XML for AniList's
  /// site importer. Null when there is nothing of that type.
  ({String fileName, Uint8List bytes})? siteExportFile(MediaType type) {
    final preview = _profilePreview;
    if (preview == null) return null;
    final entries = type == MediaType.anime
        ? preview.animeEntries
        : preview.mangaEntries;
    if (entries.isEmpty) return null;
    return _importRepository.writeXml(
      username: preview.username,
      type: type,
      entries: entries,
      useFallbackDates: _useFallbackDates,
    );
  }

  MalImportPath _chosenPath = MalImportPath.app;

  /// The path for the loaded profile's lists: forced to the site when the
  /// list is too big for the API ([listNeedsSite]).
  MalImportPath get importPath =>
      listNeedsSite ? MalImportPath.site : _chosenPath;

  void setImportPath(MalImportPath path) {
    if (_isImporting || _chosenPath == path) return;
    if (path == MalImportPath.app && listNeedsSite) return;
    _chosenPath = path;
    notifyListeners();
  }

  bool _onSiteStep = false;

  /// The second screen of the site path: save the XML files and upload them.
  bool get isOnSiteStep => _onSiteStep;

  int _siteFavoritesImported = 0;

  /// Favourites the site path imported here before showing the files.
  int get siteFavoritesImported => _siteFavoritesImported;

  final Set<MediaType> _savedXml = {};
  bool isXmlSaved(MediaType type) => _savedXml.contains(type);

  void markXmlSaved(MediaType type) {
    if (_savedXml.add(type)) notifyListeners();
  }

  void _resetSiteFlow() {
    _onSiteStep = false;
    _siteFavoritesImported = 0;
    _savedXml.clear();
  }

  /// Goes back to searching another MAL profile.
  void clearProfile() {
    if (_isImporting) return;
    ++_sourceRequestId;
    _profilePreview = null;
    _summary = null;
    _progress = null;
    _error = null;
    _resetSiteFlow();
    notifyListeners();
  }

  /// Site path: imports the selected favourites through the API (AniList's
  /// importer doesn't take them), then shows the XML files to upload.
  Future<void> continueToSite() async {
    if (_isImporting || _profilePreview == null) return;
    _siteFavoritesImported = 0;
    if (selectedNewFavoritesCount > 0) {
      final result = await _runImport(includeLists: false);
      if (result == null || result.cancelled) return;
      _siteFavoritesImported = result.importedFavorites;
      _error = result.error;
      _summary = null;
      _progress = null;
    }
    _onSiteStep = true;
    notifyListeners();
  }

  void leaveSiteStep() {
    if (!_onSiteStep) return;
    _onSiteStep = false;
    _error = null;
    notifyListeners();
  }

  Future<void> loadMalProfile(String rawInput) async {
    if (_isImporting) return;
    if (!_authViewModel.session.isAuthenticated) {
      _error = const AniListException(AniListErrorCode.signInRequired);
      notifyListeners();
      return;
    }

    final reqId = ++_sourceRequestId;
    _cancelled = false;
    _isLoadingSource = true;
    _sourceStatus = const MalImportStep(MalImportStepKind.queryingMal);
    _error = null;
    _summary = null;
    notifyListeners();

    try {
      final preview = await _importRepository.fetchMalProfilePreview(
        rawInput,
        onStatus: (status) {
          if (reqId != _sourceRequestId || isDisposed) return;
          _sourceStatus = status;
          notifyListeners();
        },
        isCancelled: () => _cancelled || reqId != _sourceRequestId,
      );
      if (reqId != _sourceRequestId) return;

      _profilePreview = preview;
      _resetSiteFlow();
      _chosenPath = MalImportPath.app;
    } catch (e) {
      if (reqId != _sourceRequestId) return;
      _profilePreview = null;
      _error = e;
    } finally {
      if (reqId == _sourceRequestId) {
        _isLoadingSource = false;
        _sourceStatus = null;
        notifyListeners();
      }
    }
  }

  void loadXmlBytes(Uint8List bytes, String fileName) {
    if (_isImporting) return;
    _error = null;
    _summary = null;
    try {
      final parsed = _importRepository.readXml(bytes);
      _xmlPreview = parsed;
      _xmlFileName = fileName;
    } catch (e) {
      _xmlPreview = null;
      _xmlFileName = null;
      _error = e;
    }
    notifyListeners();
  }

  /// The API import: the lists on the app path plus the selected
  /// favourites, or the XML file's entries.
  Future<void> startImport() async {
    await _runImport(includeLists: true);
  }

  Future<MalImportSummary?> _runImport({required bool includeLists}) async {
    if (_isImporting) return null;
    final session = _authViewModel.session;
    if (!session.isAuthenticated) {
      _error = const AniListException(AniListErrorCode.signInRequired);
      notifyListeners();
      return null;
    }

    final listEntries = <MalListEntry>[];
    var favorites = const <MalFavoriteItem>[];

    if (_selectedTab == 0) {
      final preview = _profilePreview;
      if (preview == null) return null;
      if (includeLists && importPath == MalImportPath.app) {
        listEntries
          ..addAll(preview.animeEntries)
          ..addAll(preview.mangaEntries);
      }
      favorites = preview.favorites;
    } else {
      final xml = _xmlPreview;
      if (xml == null || listNeedsSite) return null;
      listEntries.addAll(xml.allEntries);
    }

    final checkedFavCount = favorites
        .where((f) => f.selected && f.isMatched && !f.alreadyFavorited)
        .length;
    if (listEntries.isEmpty && checkedFavCount == 0) {
      _error = const MalImportException(MalImportErrorCode.nothingSelected);
      notifyListeners();
      return null;
    }

    _cancelled = false;
    _isImporting = true;
    _error = null;
    _summary = null;
    _progress = MalImportProgress(
      phase: const MalImportStep(MalImportStepKind.starting),
      processed: 0,
      total: listEntries.length + checkedFavCount,
      imported: 0,
      skipped: 0,
      notFound: 0,
      failed: 0,
    );
    notifyListeners();

    final result = await _importRepository.importToAniList(
      username: session.username,
      listEntries: listEntries,
      favoritesToImport: favorites,
      overwriteExisting: _overwriteExisting,
      useFallbackDates: _selectedTab == 0 ? _useFallbackDates : false,
      onProgress: (p) {
        _progress = p;
        notifyListeners();
      },
      isCancelled: () => _cancelled || isDisposed,
    );

    _isImporting = false;
    _summary = result;
    if (result.totalImported > 0) {
      _didImportAnything = true;
    }
    if (result.importedFavorites > 0) _markFavoritesSaved(result);
    notifyListeners();
    return result;
  }

  /// ToggleFavourite flips: once imported, a favourite must never be sent
  /// again (a second import would remove it). After a cancelled or failed
  /// run it's unknown which ones went through, so every selected one that
  /// didn't fail is treated as saved: skipping one beats removing one.
  void _markFavoritesSaved(MalImportSummary result) {
    final preview = _profilePreview;
    if (preview == null) return;
    final failed = result.failedTitles.toSet();
    _profilePreview = MalProfilePreview(
      username: preview.username,
      animeEntries: preview.animeEntries,
      mangaEntries: preview.mangaEntries,
      favorites: [
        for (final f in preview.favorites)
          f.selected &&
                  f.isMatched &&
                  !f.alreadyFavorited &&
                  !failed.contains(f.aniListName ?? f.name)
              ? f.copyWith(alreadyFavorited: true, selected: false)
              : f,
      ],
      animeUnavailable: preview.animeUnavailable,
      mangaUnavailable: preview.mangaUnavailable,
      favoritesError: preview.favoritesError,
    );
  }

  void cancelImport() {
    if (!_isImporting) return;
    _cancelled = true;
    notifyListeners();
  }

  void clearSummary() {
    if (_isImporting) return;
    _summary = null;
    _progress = null;
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelled = true;
    super.dispose();
  }
}
