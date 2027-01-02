import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/planned_additions.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';

/// Where a title of another person's list is on the viewer's.
typedef OwnPlace = ({MediaListStatus status, double score});

/// Another person's lists on a page of their own, and what of them the viewer
/// has or puts on theirs.
class PersonListViewModel extends UserProfileViewModel with ListFiltering {
  PersonListViewModel({
    required super.username,
    required super.userRepository,
    required super.mediaRepository,
    required super.authViewModel,
    required this._myList,
  }) : _lists = mediaRepository {
    selectedStatus = MediaListStatus.current;
    _myList.addListener(notifyListeners);
  }

  final MediaRepository _lists;
  final MyListViewModel _myList;

  MediaType _listType = MediaType.anime;
  MediaType get listType => _listType;

  void setListType(MediaType type) {
    if (_listType == type) return;
    _listType = type;
    resetFilters();
    notifyListeners();
    unawaited(loadUserList(type));
  }

  @override
  List<MediaListEntry> get allEntries => listFor(_listType);

  @override
  Future<Map<int, Set<String>>> readListTags() =>
      _lists.getListTags(userName: username, type: _listType);

  String _scoreFormat = '';

  /// The system this person scores in; empty until a list came.
  String get scoreFormat => _scoreFormat;

  @override
  Future<List<MediaListEntry>> readList(
    String userName,
    MediaType type, {
    required bool force,
  }) async {
    final list = await _lists.getPersonList(
      userName: userName,
      type: type,
      forceRefresh: force,
    );
    _scoreFormat = list.scoreFormat;
    return list.entries;
  }

  /// Opens [status]'s list (null: All) in the order it is best read.
  void openList(MediaListStatus? status) {
    if (status == selectedStatus) return;
    sortBy(
      status == MediaListStatus.completed
          ? ListSortOption.completion
          : ListSortOption.updated,
    );
    setSelectedStatus(status);
  }

  /// Whether the completed titles are shown under the year of each.
  bool get isByYear =>
      selectedStatus == MediaListStatus.completed &&
      sortOption == ListSortOption.completion;

  bool get _isOwn =>
      authViewModel.session.username.toLowerCase() == username.toLowerCase();

  /// Whether there is another list to compare this one with.
  bool get _hasMine => authViewModel.session.isAuthenticated && !_isOwn;

  /// Whether what the viewer does not have is known for sure.
  bool get knowsMine => _hasMine && _myList.hasLoadedType(listType);

  late final _planned = PlannedAdditions(_myList)..addListener(notifyListeners);

  OwnPlace? placeOf(int mediaId) {
    if (!_hasMine || _planned.isLeaving(mediaId)) return null;
    final entry = _myList.findEntry(mediaId);
    if (entry != null) return (status: entry.status, score: entry.score);
    return _planned.isAdded(mediaId)
        ? (status: MediaListStatus.planning, score: 0)
        : null;
  }

  /// How many titles of the list on screen the viewer has too.
  int get inCommon {
    final mine = {
      for (final entry in _myList.entriesFor(listType)) entry.mediaId,
      ..._planned.added,
    }..removeAll(_planned.leaving);
    return statusEntries.where((entry) => mine.contains(entry.mediaId)).length;
  }

  bool canUndo(int mediaId) => _planned.isAdded(mediaId);

  /// Puts a title on the viewer's Planning: it shows at once.
  Future<void> addToPlanning(Media media) async {
    if (knowsMine) await _planned.add(media);
  }

  Future<void> undoAdd(int mediaId) => _planned.undo(mediaId);

  @override
  void dispose() {
    _myList.removeListener(notifyListeners);
    _planned.dispose();
    super.dispose();
  }
}
