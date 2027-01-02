import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/foundation.dart';

/// The first page of AniX's own forum, and what the person is writing for it.
class AniXForumViewModel extends ChangeNotifier with SafeChangeNotifier {
  AniXForumViewModel({
    required this._repository,
    required this._authViewModel,
    required this._profileViewModel,
  }) {
    _changes = _repository.changes.listen((_) {
      _loadedAt = null;
      if (_home != null) unawaited(load());
    });
  }

  static const Duration _staleAfter = Duration(minutes: 2);
  static const Duration _newsEvery = Duration(hours: 1);

  final AniXForumRepository _repository;
  final AuthViewModel _authViewModel;
  final ProfileViewModel _profileViewModel;
  late final StreamSubscription<AniXForumChange> _changes;

  /// Whether this build has AniX's forum at all.
  bool get isAvailable => _repository.isAvailable;
  bool get isSignedIn => _authViewModel.session.isAuthenticated;

  AniXForumHome? _home;
  AniXForumHome? get home => _home;

  bool _isLoading = false;

  Object? _error;
  Object? get error => _error;

  bool _hasNews = false;

  /// Whether AniX has something new for the viewer, an announcement too, or,
  /// on a phone that moderates, whether something waits for it.
  bool get hasNews => _hasNews;

  bool _isTeam = false;

  /// Whether this phone speaks for AniX: it answers and decides, but doesn't
  /// write, vote or like as a person.
  bool get isTeam => _isTeam;

  /// The codes of the QRs that ask this phone to moderate.
  Stream<String> get pairingCodes => _repository.pairingCodes;

  Future<void> pair(String code) => _repository.pair(code);

  DateTime? _loadedAt;
  DateTime? _askedNewsAt;
  int _requestId = 0;

  Future<void> refreshIfStale() async {
    final loadedAt = _loadedAt;
    if (_isLoading ||
        loadedAt != null && DateTime.now().difference(loadedAt) < _staleAfter) {
      return;
    }
    await load();
  }

  Future<void> load() async {
    final id = ++_requestId;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final isTeam = await _repository.isTeam();
      final home = await _repository.getHome();
      if (id != _requestId) return;
      _home = home;
      _isTeam = isTeam;
      _hasNews = home.unreadCount > 0 || home.waitingCount > 0;
      _loadedAt = _askedNewsAt = DateTime.now();
      if (home.announcement case final newest?) {
        unawaited(
          _repository.markAnnouncementSeen(newest.id).catchError((_) {}),
        );
      }
    } catch (e) {
      if (id != _requestId) return;
      _error = e;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// For the dot beside "Forum" while the Feed is on screen. Only a hint: a
  /// failure says nothing.
  Future<void> checkNews() async {
    final askedAt = _askedNewsAt;
    if (!isAvailable ||
        !isSignedIn ||
        askedAt != null && DateTime.now().difference(askedAt) < _newsEvery) {
      return;
    }
    _askedNewsAt = DateTime.now();
    try {
      final news = await _repository.getNews(
        after: await _repository.getSeenAnnouncement(),
      );
      _isTeam = await _repository.isTeam();
      _hasNews =
          news.threads.isNotEmpty ||
          news.announcements.isNotEmpty ||
          news.waiting > 0;
      notifyListeners();
    } catch (_) {}
  }

  /// Whether to explain the forum to who opens it: once per phone, and never to
  /// AniX itself.
  Future<bool> wantsGuide() async {
    try {
      return !await _repository.isGuideSeen() && !await _repository.isTeam();
    } catch (_) {
      return false;
    }
  }

  Future<void> markGuideSeen() => _repository.markGuideSeen();

  AniXDraft _draft = const AniXDraft();

  /// What is being written, kept while it isn't sent.
  AniXDraft get draft => _draft;

  /// Tells nobody: only the sheet that writes it shows it.
  void keepDraft(AniXDraft draft) => _draft = draft;

  bool _sentPrivately = false;

  /// Whether the last one sent was only for AniX.
  bool get sentPrivately => _sentPrivately;

  Future<bool> termsAccepted() => _repository.termsAccepted();
  Future<void> acceptTerms() => _repository.acceptTerms();

  bool _isSending = false;
  bool get isSending => _isSending;

  /// Sends the [draft]; the new thread's id, or null when it couldn't yet.
  Future<int?> send() async {
    if (!isSignedIn || _isTeam || _isSending || !_draft.canSend) return null;
    _isSending = true;
    notifyListeners();
    try {
      final id = await _repository.startThread(
        _draft,
        avatarUrl: _profileViewModel.profile?.avatarUrl,
      );
      _sentPrivately = _draft.isPrivate;
      _draft = const AniXDraft();
      return id;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Map<String, AniXAnnouncementText> _announcementDraft = const {};

  /// The announcement AniX is writing, by language, kept while it isn't
  /// published.
  Map<String, AniXAnnouncementText> get announcementDraft => _announcementDraft;

  /// Tells nobody: only the sheet that writes it shows it.
  void keepAnnouncementDraft(Map<String, AniXAnnouncementText> texts) =>
      _announcementDraft = texts;

  /// Publishes [texts] to everyone or puts them in the place of what one
  /// [corrects].
  Future<void> announce(
    Map<String, AniXAnnouncementText> texts, {
    AniXAnnouncement? corrects,
  }) async {
    await _repository.announce(texts, id: corrects?.id);
    if (corrects == null) _announcementDraft = const {};
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
