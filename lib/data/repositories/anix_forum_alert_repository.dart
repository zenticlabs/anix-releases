import 'dart:math';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/repositories/phone_notification_texts.dart';
import 'package:anix/data/services/phone_notification_service.dart';
import 'package:anix/domain/models/anix_announcement.dart';

/// Tells on the phone, from the background check, what AniX announces and that
/// it answered or moved on what the viewer wrote in its forum. What waits for
/// AniX is told by its server instead (a message on Discord), at once.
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
  static const int _firstAnnouncementId = 0x70000000;

  /// Whether this build has AniX's forum at all.
  bool get isAvailable => _forum.isAvailable;

  Future<void> check() async {
    if (!_forum.isAvailable || !await _service.isEnabled()) return;
    final (:checkedAt, :changedAt, :announcement) = await _service
        .getForumPosition();
    final now = _now().millisecondsSinceEpoch ~/ 1000;
    if (now - checkedAt < every.inSeconds && now >= checkedAt) return;
    // What was read in the app is known too.
    final known = announcement == null
        ? null
        : max(announcement, await _forum.getSeenAnnouncement());
    final news = await _forum.getNews(after: known);
    final fresh = [
      for (final thread in news.threads)
        if (thread.changedAt > changedAt) thread,
    ]..sort((a, b) => a.changedAt.compareTo(b.changedAt));
    await _service.saveForumPosition((
      checkedAt: now,
      changedAt: fresh.isEmpty ? changedAt : fresh.last.changedAt,
      announcement: [
        known ?? 0,
        for (final one in news.announcements) one.id,
      ].reduce(max),
    ));
    // The first answer only says where the announcements are: what came before
    // the phone listened is old.
    if (known != null) await _announce(news.announcements);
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

  /// Oldest first, as they came.
  Future<void> _announce(List<AniXAnnouncement> announcements) async {
    if (announcements.isEmpty || !await _service.areAnnouncementsEnabled()) {
      return;
    }
    final texts = await _texts();
    for (final one in announcements.reversed) {
      await _service.show(
        id: _firstAnnouncementId + one.id % 0x10000000,
        title: texts.announcementTitle(one),
        body: texts.announcementBody(one),
        channelName: texts.announcementsChannelName(),
        channelDescription: texts.announcementsChannelDescription(),
        channelId: PhoneNotificationService.announcementsChannelId,
      );
    }
  }

  /// Forgets what was told (signing out).
  Future<void> clear() => _service.saveForumPosition(null);
}
