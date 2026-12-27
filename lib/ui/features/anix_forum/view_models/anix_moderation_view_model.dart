import 'dart:async';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// What waits for AniX, one at a time, on a phone that moderates.
class AniXModerationViewModel extends ChangeNotifier with SafeChangeNotifier {
  AniXModerationViewModel({required this._repository}) {
    _changes = _repository.changes.listen((_) {
      if (_ownChanges > 0) {
        _ownChanges--;
      } else {
        unawaited(load());
      }
    });
  }

  final AniXForumRepository _repository;
  late final StreamSubscription<AniXForumChange> _changes;

  /// Decisions made here, already shown, that the repository will tell of:
  /// one for each that works.
  int _ownChanges = 0;

  List<AniXQueueItem>? _items;

  /// The first is the one being decided; null until they arrive.
  List<AniXQueueItem>? get items => _items;

  AniXQueueItem? get current => _items?.firstOrNull;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isActing = false;
  bool get isActing => _isActing;

  Object? _error;
  Object? get error => _error;

  int _requestId = 0;

  Future<void> load() async {
    final id = ++_requestId;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final items = await _repository.getQueue();
      if (id != _requestId) return;
      _items = _inOrder(items);
    } catch (e) {
      if (id != _requestId) return;
      _error = e;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// As they were on screen, then the new ones, oldest first.
  List<AniXQueueItem> _inOrder(List<AniXQueueItem> items) {
    final shown = [
      for (final item in _items ?? const <AniXQueueItem>[]) item.key,
    ];
    final places = {
      for (final (index, item) in items.indexed)
        item: shown.contains(item.key)
            ? shown.indexOf(item.key)
            : shown.length + index,
    };
    return [...items]..sort((a, b) => places[a]!.compareTo(places[b]!));
  }

  /// Leaves the current one for the end.
  void putOff() {
    final items = _items;
    if (items == null || items.length < 2 || _isActing) return;
    _items = [...items.skip(1), items.first];
    notifyListeners();
  }

  /// Brings [item] to the front.
  void pick(AniXQueueItem item) {
    if (_isActing) return;
    _items = [
      item,
      for (final other in _items ?? const <AniXQueueItem>[])
        if (other.key != item.key) other,
    ];
    notifyListeners();
  }

  /// Does [action] and takes [item] out of the queue once it worked.
  Future<T> _decide<T>(AniXQueueItem item, Future<T> Function() action) async {
    _isActing = true;
    _ownChanges++;
    notifyListeners();
    try {
      final result = await action();
      // A list asked for before this would bring it back.
      _requestId++;
      _isLoading = false;
      _items = [
        for (final other in _items ?? const <AniXQueueItem>[])
          if (other.key != item.key) other,
      ];
      _drafts.remove(item.key);
      return result;
    } catch (e) {
      _ownChanges--;
      // Its author deleted it, or it was decided elsewhere.
      if (e is AniXForumException && e.code == AniXForumErrorCode.notFound) {
        unawaited(load());
      }
      rethrow;
    } finally {
      _isActing = false;
      notifyListeners();
    }
  }

  final Map<String, String> _drafts = {};
  String draftFor(AniXQueueItem item) => _drafts[item.key] ?? '';
  void keepDraft(AniXQueueItem item, String text) => _drafts[item.key] = text;

  /// Answers as AniX; a thread that waits is published with it.
  Future<void> answer(
    AniXQueueItem item,
    String text, {
    AniXProgress? progress,
  }) => _decide(
    item,
    () => _repository.answer(
      item.threadId,
      text,
      progress: progress,
      publishes: item.kind == AniXQueueKind.thread,
      isMain: true,
    ),
  );

  Future<void> approve(AniXQueueItem item) => _decide(
    item,
    () => _repository.approve(item.threadId, postId: item.postId),
  );

  Future<void> refuse(
    AniXQueueItem item,
    AniXRefusal refusal, {
    String note = '',
  }) => _decide(
    item,
    () => _repository.refuse(
      item.threadId,
      refusal,
      postId: item.postId,
      note: note,
    ),
  );

  Future<void> keep(AniXQueueItem item) =>
      _decide(item, () => _repository.keepReported(item.reportId));

  /// A private one that needs no answer.
  Future<void> markHandled(AniXQueueItem item) =>
      _decide(item, () => _repository.markHandled(item.threadId));

  Future<void> delete(AniXQueueItem item) => _decide(item, () {
    final postId = item.postId;
    return postId == null
        ? _repository.deleteThread(item.threadId)
        : _repository.deletePost(postId);
  });

  /// Deletes it and bans who wrote it; what undoes the ban ([unban]).
  Future<int> ban(AniXQueueItem item) async {
    final person = await _decide(
      item,
      () => _repository.banAuthor(item.threadId, postId: item.postId),
    );
    // The rest that person had waiting leaves too.
    unawaited(load());
    return person;
  }

  Future<void> unban(int person) => _repository.unban(person);

  Future<void> stopModerating() async {
    _ownChanges++;
    try {
      await _repository.stopModerating();
    } catch (_) {
      _ownChanges--;
      rethrow;
    }
  }

  @override
  void dispose() {
    unawaited(_changes.cancel());
    super.dispose();
  }
}
