import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// What this phone wrote in AniX's forum, and who it blocked there.
class AniXMineViewModel extends ChangeNotifier with SafeChangeNotifier {
  AniXMineViewModel({required this._repository}) {
    _changes = _repository.changes.listen((_) => load());
  }

  final AniXForumRepository _repository;
  late final StreamSubscription<AniXForumChange> _changes;

  List<AniXThread>? _threads;

  /// Null until they arrive.
  List<AniXThread>? get threads => _threads;

  List<AniXBlock> _blocked = const [];
  List<AniXBlock> get blocked => _blocked;

  Object? _error;
  Object? get error => _error;

  bool _isErasing = false;
  bool get isErasing => _isErasing;

  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    _error = null;
    notifyListeners();
    try {
      final (threads, blocked) = await (
        _repository.getMine(),
        _repository.getBlocked(),
      ).wait;
      if (id != _requestId) return;
      _threads = threads;
      _blocked = blocked;
    } on ParallelWaitError<
      (List<AniXThread>?, List<AniXBlock>?),
      (AsyncError?, AsyncError?)
    > catch (e) {
      if (id != _requestId) return;
      _error = (e.errors.$1 ?? e.errors.$2)?.error;
    }
    notifyListeners();
  }

  Future<void> unblock(AniXBlock block) => _repository.unblock(block.id);

  Future<void> eraseAll() async {
    if (_isErasing) return;
    _isErasing = true;
    notifyListeners();
    try {
      await _repository.eraseAll();
    } finally {
      _isErasing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
