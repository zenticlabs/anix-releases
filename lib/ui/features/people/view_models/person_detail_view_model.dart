import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// The details of a character or person, and whether they are a favourite.
abstract class PersonDetailViewModel<T extends PersonDetail>
    extends ChangeNotifier
    with SafeChangeNotifier {
  PersonDetailViewModel({required this._authViewModel});

  final AuthViewModel _authViewModel;

  T? _detail;
  bool _isLoading = true;
  Object? _error;

  T? get detail => _detail;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  bool _isSavingFavourite = false;

  @protected
  Future<T> fetch();

  @protected
  T withFavourite(T detail, {required bool favourite});

  @protected
  Future<void> saveFavourite(T detail, {required bool favourite});

  Future<void> load() async {
    if (_error != null) {
      _error = null;
      _isLoading = true;
      notifyListeners();
    }
    try {
      _detail = await fetch();
    } catch (e) {
      _error = e;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Adds them to the viewer's favourites or takes them out, showing it at
  /// once; when AniList refuses, goes back and rethrows.
  Future<void> toggleFavourite() async {
    final before = _detail;
    if (before == null || _isSavingFavourite || !isSignedIn) return;
    final favourite = !before.isFavourite;
    _isSavingFavourite = true;
    _detail = withFavourite(before, favourite: favourite);
    notifyListeners();
    try {
      await saveFavourite(before, favourite: favourite);
    } catch (_) {
      _detail = before;
      rethrow;
    } finally {
      _isSavingFavourite = false;
      notifyListeners();
    }
  }
}
