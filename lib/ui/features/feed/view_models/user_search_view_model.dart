import 'dart:async';

import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/foundation.dart';

/// Searches AniList users as the viewer types, for the user search sheet.
class UserSearchViewModel extends ChangeNotifier with SafeChangeNotifier {
  UserSearchViewModel({
    required this._userRepository,
    required this._authViewModel,
    this.debounce = const Duration(milliseconds: 350),
  });

  final UserRepository _userRepository;
  final AuthViewModel _authViewModel;
  final Duration debounce;

  Timer? _debounceTimer;
  List<SocialUserSummary> _results = const [];
  bool _isLoading = false;
  Object? _error;
  String _query = '';
  int _requestId = 0;

  List<SocialUserSummary> get results => _results;
  bool get isLoading => _isLoading;

  /// Whether a search starts once the typing pauses.
  bool get isWaiting => _debounceTimer?.isActive ?? false;
  Object? get error => _error;

  /// The typed name without spaces or leading `@`s.
  static String cleanUsername(String raw) =>
      raw.trim().replaceFirst(RegExp(r'^@+'), '');

  /// Schedules a search for [raw]; clearing the field resets the results.
  void onQueryChanged(String raw) {
    _debounceTimer?.cancel();
    _query = cleanUsername(raw);
    if (_query.isEmpty) {
      _requestId++;
      _results = const [];
      _isLoading = false;
      _error = null;
      notifyListeners();
      return;
    }
    _debounceTimer = Timer(debounce, search);
    notifyListeners();
  }

  /// Searches the current query now (also the error state's retry).
  Future<void> search() async {
    final query = _query;
    if (query.isEmpty || isDisposed) return;
    final req = ++_requestId;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final users = await _userRepository.searchUsers(query);
      if (req != _requestId) return;
      _results = users;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      if (req != _requestId) return;
      _error = e;
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isViewer(SocialUserSummary user) =>
      _authViewModel.session.isViewer(user);

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
