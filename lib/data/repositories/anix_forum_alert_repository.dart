import 'dart:math';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/data/services/phone_notification_service.dart';

/// Tells on the phone, from the background check, that AniX answered or moved
/// on what the viewer wrote in its forum. What waits for AniX is told by its
/// server instead (a message on Discord), at once.
class AniXForumAlertRepository {
  AniXForumAlertRepository({
    required this._forum,
    required this._service,
    required this._texts,
    this._now = DateTime.now,
  });

  final AniXForumRepository _forum;
  final PhoneNotificationService _service;
  final Future<PhoneNotificationTexts> Function() _texts;
  final DateTime Function() _now;

  /// The least between two requests: AniX takes days to answer, and its
  /// server is a free one.
  static const Duration every = Duration(hours: 2);

  /// Most notifications posted per check.
  static const int maxPosted = 3;

  /// Away from the numbers of AniList's inbox and of the episodes.
  static const int _firstId = 0x60000000;

  Future<void> check() async {
    if (!_forum.isAvailable || !await _service.isEnabled()) return;
    final (:checkedAt, :changedAt) = await _service.getForumPosition();
    final now = _now().millisecondsSinceEpoch ~/ 1000;
    if (now - checkedAt < every.inSeconds && now >= checkedAt) return;
    final news = await _forum.getNews();
    final fresh = [
      for (final thread in news.threads)
        if (thread.changedAt > changedAt) thread,
    ]..sort((a, b) => a.changedAt.compareTo(b.changedAt));
    await _service.saveForumPosition((
      checkedAt: now,
      changedAt: fresh.isEmpty ? changedAt : fresh.last.changedAt,
    ));
    if (fresh.isEmpty) return;
    final texts = await _texts();
    for (final thread in fresh.skip(max(0, fresh.length - maxPosted))) {
      await _service.show(
        // The same thread replaces what it said before.
        id: _firstId + thread.id % 0x10000000,
        title: texts.forumTitle(thread),
        body: texts.forumBody(thread),
        channelName: texts.forumChannelName(),
        channelDescription: texts.forumChannelDescription(),
        channelId: PhoneNotificationService.forumChannelId,
      );
    }
  }

  /// Forgets what was told (signing out).
  Future<void> clear() => _service.saveForumPosition(null);
}
