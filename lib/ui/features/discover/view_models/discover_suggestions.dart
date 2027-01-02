import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/search_suggestions.dart';
import 'package:flutter/foundation.dart';

/// Shortest text that asks AniList for suggestions.
const int minSuggestionTextLength = 3;

/// Explore's suggestions under the search field: titles and characters
/// matching what is typed, one lookup on the wire at a time.
mixin DiscoverSuggestions on ChangeNotifier {
  MediaRepository get suggestionsRepository;

  /// The titles suggested: anime, manga or, when null, both.
  MediaType? get suggestionsType;

  SearchSuggestions _suggestions = SearchSuggestions.empty;

  /// Titles and characters matching [suggestionQuery], shown while typing.
  SearchSuggestions get suggestions => _suggestions;

  String _suggestionQuery = '';
  String get suggestionQuery => _suggestionQuery;

  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  Object? _suggestionsError;
  Object? get suggestionsError => _suggestionsError;

  bool _suggestionsPaused = false;

  /// Whether the last look up was skipped to spare AniList's request limit.
  bool get suggestionsPaused => _suggestionsPaused;

  int _suggestionsRequestId = 0;
  bool _suggestionsInFlight = false;

  /// Looks up suggestions for [text]; shorter texts just clear them.
  ///
  /// At most one lookup is on the wire: text typed meanwhile waits for it
  /// and then only the latest text is looked up. When the rate-limit quota
  /// is tight the lookup is skipped (no error), leaving it to the full
  /// search.
  Future<void> fetchSuggestions(String text) async {
    final query = text.trim();
    _suggestionsRequestId++;
    _suggestionQuery = query;
    _suggestionsError = null;
    _suggestionsPaused = false;
    if (query.length < minSuggestionTextLength) {
      _suggestions = SearchSuggestions.empty;
      _isLoadingSuggestions = false;
      notifyListeners();
      return;
    }
    _isLoadingSuggestions = true;
    notifyListeners();
    if (_suggestionsInFlight) return;

    _suggestionsInFlight = true;
    try {
      String? lookedUp;
      while (_isLoadingSuggestions && lookedUp != _suggestionQuery) {
        final requestId = _suggestionsRequestId;
        lookedUp = _suggestionQuery;
        var items = SearchSuggestions.empty;
        Object? error;
        var isPaused = false;
        try {
          items = await suggestionsRepository.searchSuggestions(
            lookedUp,
            type: suggestionsType,
          );
        } on AniListException catch (e) {
          isPaused = e.code == AniListErrorCode.rateLimited;
          if (!isPaused) error = e;
        } catch (e) {
          error = e;
        }
        if (requestId != _suggestionsRequestId &&
            lookedUp != _suggestionQuery) {
          continue;
        }
        _suggestions = items;
        _suggestionsError = error;
        _suggestionsPaused = isPaused;
        _isLoadingSuggestions = false;
        notifyListeners();
      }
    } finally {
      _suggestionsInFlight = false;
    }
  }

  /// Drops pending and shown suggestions.
  void cancelSuggestions() {
    _suggestionsRequestId++;
    _suggestions = SearchSuggestions.empty;
    _suggestionQuery = '';
    _isLoadingSuggestions = false;
    _suggestionsError = null;
    _suggestionsPaused = false;
  }
}
