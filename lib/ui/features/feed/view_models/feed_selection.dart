import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:flutter/foundation.dart';

/// Selection for bulk delete (long-press on own activities).
mixin FeedSelection on ChangeNotifier {
  List<FeedActivityItem> get activities;
  bool isOwnActivity(FeedActivityItem item);
  Future<void> deleteActivity(FeedActivityItem item);

  final Set<int> _selectedIds = <int>{};
  bool _isDeletingSelected = false;

  Set<int> get selectedIds => Set.unmodifiable(_selectedIds);
  bool get hasSelection => _selectedIds.isNotEmpty;
  bool get isDeletingSelected => _isDeletingSelected;
  bool isSelected(int activityId) => _selectedIds.contains(activityId);

  /// Toggles [item]; returns false when it can't be selected (not own, or a
  /// bulk delete is running).
  bool toggleSelection(FeedActivityItem item) {
    if (!isOwnActivity(item) || _isDeletingSelected) return false;
    if (!_selectedIds.add(item.id)) _selectedIds.remove(item.id);
    notifyListeners();
    return true;
  }

  /// Selects the whole deck, or clears it when it is already all selected.
  bool toggleDeckSelection(FeedActivityDeckGroup group) {
    if (!isOwnActivity(group.latest) || _isDeletingSelected) return false;
    final ids = group.items.map((item) => item.id).toList();
    if (ids.every(_selectedIds.contains)) {
      _selectedIds.removeAll(ids);
    } else {
      _selectedIds.addAll(ids);
    }
    notifyListeners();
    return true;
  }

  /// Takes an activity that is gone out of the selection.
  @protected
  void deselect(int activityId) => _selectedIds.remove(activityId);

  void clearSelection() {
    if (_selectedIds.isEmpty) return;
    _selectedIds.clear();
    notifyListeners();
  }

  /// Selected activities that are still listed and can be deleted.
  List<FeedActivityItem> get selectedOwnActivities => activities
      .where((item) => _selectedIds.contains(item.id) && isOwnActivity(item))
      .toList();

  /// Deletes [targets] one by one; returns the ids actually deleted.
  Future<List<int>> deleteSelected(List<FeedActivityItem> targets) async {
    if (_isDeletingSelected) return const [];
    _isDeletingSelected = true;
    notifyListeners();
    final deleted = <int>[];
    for (final item in targets) {
      try {
        await deleteActivity(item);
        _selectedIds.remove(item.id);
        deleted.add(item.id);
      } catch (_) {
        // Counted by the caller as targets.length - deleted.length.
      }
    }
    _isDeletingSelected = false;
    notifyListeners();
    return deleted;
  }
}
