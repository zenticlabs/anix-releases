import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/series_grouping.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/foundation.dart';

/// The series My List shows in one card: the anime of Completed and All, as
/// cards. Follows [MyListViewModel]; nothing changes on the AniList account.
class SeriesGroupsViewModel extends ChangeNotifier with SafeChangeNotifier {
  SeriesGroupsViewModel({
    required this._list,
    required this._mediaRepository,
    required this._authViewModel,
    this._preferences,
  }) {
    _list.addListener(_onListChanged);
    unawaited(_restoreOpened());
    _onListChanged();
  }

  final MyListViewModel _list;
  final MediaRepository _mediaRepository;
  final AuthViewModel _authViewModel;
  final ListPreferencesRepository? _preferences;

  final Set<int> _opened = {};

  Future<void> _restoreOpened() async =>
      _opened.addAll(await _preferences?.loadOpenedSeries() ?? const {});

  /// Remembers that the page of [group] was opened; whether it is the first
  /// time. A season completed since doesn't make a series new again.
  bool markOpened(SeriesGroup group) {
    final ids = {for (final part in group.completed) part.media.id};
    final isFirst = !ids.any(_opened.contains);
    if (isFirst) {
      _opened.addAll(ids);
      unawaited(_preferences?.saveOpenedSeries(_opened));
    }
    return isFirst;
  }

  @override
  void dispose() {
    _list.removeListener(_onListChanged);
    super.dispose();
  }

  SeriesLinks? _links;
  Map<int, SeriesGroup>? _groups;
  bool _loading = false;

  /// Whether [_links] came from AniList in this session.
  bool _fresh = false;

  /// Completed titles that a read didn't know: not asked for again.
  Set<int> _givenUp = const {};
  DateTime? _failedAt;
  static const _retryAfter = Duration(minutes: 1);

  Map<int, SeriesGroup> get _byMediaId {
    final links = _links;
    if (links == null) return const {};
    return _groups ??= SeriesGrouping.group(
      _list.entriesFor(MediaType.anime),
      links,
    );
  }

  /// The series of a completed title, if it has others completed too.
  SeriesGroup? groupOf(int mediaId) => _byMediaId[mediaId];

  bool get _listCanGroup =>
      _list.selectedType == MediaType.anime &&
      _list.customList == null &&
      _list.viewMode == ListViewMode.list &&
      (_list.selectedStatus == null ||
          _list.selectedStatus == MediaListStatus.completed);

  /// The series [entry]'s card stands for on the list on screen.
  SeriesGroup? cardGroupOf(MediaListEntry entry) =>
      _listCanGroup ? groupOf(entry.mediaId) : null;

  /// [entries] with one title per series, in the order on screen as if the
  /// series were that one title.
  List<MediaListEntry> collapse(List<MediaListEntry> entries) {
    final byStandIn = <MediaListEntry, MediaListEntry>{};
    final seen = <SeriesGroup>{};
    for (final entry in entries) {
      final group = cardGroupOf(entry);
      if (group != null && !seen.add(group)) continue;
      byStandIn[group?.asEntry ?? entry] = entry;
    }
    if (seen.isEmpty) return entries;
    return [
      for (final standIn in MediaListQuery.sort(
        byStandIn.keys,
        by: _list.sortOption,
        ascending: _list.sortAscending,
      ))
        byStandIn[standIn]!,
    ];
  }

  void _onListChanged() {
    _groups = null;
    if (_listCanGroup) unawaited(_loadLinks());
    notifyListeners();
  }

  /// Once a session, and again when a title completed since isn't known.
  Future<void> _loadLinks() async {
    final session = _authViewModel.session;
    if (_loading || !session.hasUser) return;
    final completed = {
      for (final entry in _list.entriesFor(MediaType.anime))
        if (entry.status == MediaListStatus.completed) entry.mediaId,
    };
    bool isKnown(int id) =>
        (_fresh && (_links?.asked.contains(id) ?? false)) ||
        _givenUp.contains(id);
    if (completed.every(isKnown)) return;
    final failedAt = _failedAt;
    if (failedAt != null && DateTime.now().difference(failedAt) < _retryAfter) {
      return;
    }
    _loading = true;
    final reload = _fresh;
    try {
      if (_links == null) {
        final saved = await _mediaRepository.savedSeriesLinks(
          userName: session.username,
          type: MediaType.anime,
        );
        if (saved != null) _show(saved);
      }
      final links = await _mediaRepository.getSeriesLinks(
        userName: session.username,
        type: MediaType.anime,
        forceRefresh: reload,
      );
      _fresh = true;
      _givenUp = completed.difference(links.asked);
      _show(links);
    } catch (_) {
      // The list stays as it is without them.
      _failedAt = DateTime.now();
    } finally {
      _loading = false;
    }
  }

  void _show(SeriesLinks links) {
    _links = links;
    _groups = null;
    notifyListeners();
  }
}
