import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AppNotification.fromJson parses Airing, ActivityReply, Following, and MediaDataChange',
    () {
      final airing = AppNotification.fromJson({
        'id': 1,
        'type': 'AIRING',
        'episode': 24,
        'contexts': ['Episode ', ' of ', ' aired'],
        'createdAt': 1700000000,
        'media': {
          'id': 10,
          'type': 'ANIME',
          'title': {'userPreferred': 'Frieren'},
        },
      });
      expect(airing, isNotNull);
      expect(
        AniListNotificationCategory.airing.apiTypes,
        contains(airing!.type),
      );
      expect(airing.headlinePrefix(ptL10n), 'Episódio 24 de ');
      expect(airing.highlightText, 'Frieren');
      expect(airing.headlineSuffix(ptL10n), ' já foi ao ar.');

      final reply = AppNotification.fromJson({
        'id': 2,
        'type': 'ACTIVITY_REPLY_SUBSCRIBED',
        'activityId': 99,
        'createdAt': 1700000100,
        'user': {'id': 20, 'name': 'hana'},
      });
      expect(reply, isNotNull);
      expect(
        AniListNotificationCategory.activity.apiTypes,
        contains(reply!.type),
      );
      expect(reply.highlightText, 'hana');
      expect(
        reply.headlineSuffix(ptL10n),
        ' comentou em uma atividade que você acompanha.',
      );
      expect(reply.detail, isNull);

      final follow = AppNotification.fromJson({
        'id': 3,
        'type': 'FOLLOWING',
        'createdAt': 1700000200,
        'user': {'id': 21, 'name': 'akira'},
      });
      expect(follow, isNotNull);
      expect(
        AniListNotificationCategory.follows.apiTypes,
        contains(follow!.type),
      );
      expect(follow.headlineSuffix(ptL10n), ' começou a seguir você.');

      final mediaChange = AppNotification.fromJson({
        'id': 4,
        'type': 'MEDIA_DATA_CHANGE',
        'reason': 'Nova sinopse',
        'createdAt': 1700000300,
        'media': {
          'id': 12,
          'type': 'MANGA',
          'title': {'userPreferred': 'Vagabond'},
        },
      });
      expect(mediaChange, isNotNull);
      expect(
        AniListNotificationCategory.media.apiTypes,
        contains(mediaChange!.type),
      );
      expect(mediaChange.detail, 'Nova sinopse');

      final mediaMerge = AppNotification.fromJson({
        'id': 5,
        'type': 'MEDIA_MERGE',
        'reason': 'Obras duplicadas unificadas',
        'createdAt': 1700000400,
        'media': {
          'id': 13,
          'type': 'ANIME',
          'title': {'userPreferred': 'Monogatari'},
        },
      });
      expect(mediaMerge, isNotNull);
      expect(
        AniListNotificationCategory.media.apiTypes,
        contains(mediaMerge!.type),
      );
      expect(
        mediaMerge.headlineSuffix(ptL10n),
        ' recebeu uma mesclagem no catálogo.',
      );

      final mediaDeleted = AppNotification.fromJson({
        'id': 6,
        'type': 'MEDIA_DELETION',
        'deletedMediaTitle': 'Entrada Teste',
        'reason': 'Removido',
        'createdAt': 1700000500,
      });
      expect(mediaDeleted, isNotNull);
      expect(
        AniListNotificationCategory.media.apiTypes,
        contains(mediaDeleted!.type),
      );
      expect(mediaDeleted.highlightText, 'Entrada Teste');
      expect(
        mediaDeleted.headlineSuffix(ptL10n),
        ' foi removido do catálogo do AniList.',
      );

      final prefs = NotificationPreferences.fromViewerJson({
        'id': 7,
        'options': {
          'airingNotifications': false,
          'notificationOptions': [
            {'type': 'ACTIVITY_REPLY', 'enabled': true},
            {'type': 'FOLLOWING', 'enabled': false},
          ],
        },
      });
      expect(prefs.airingNotifications, isFalse);
      expect(prefs.isEnabled('ACTIVITY_REPLY'), isTrue);
      expect(prefs.isEnabled('FOLLOWING'), isFalse);
      expect(
        prefs.toOptionInputs(),
        containsAll([
          {'type': 'ACTIVITY_REPLY', 'enabled': true},
          {'type': 'FOLLOWING', 'enabled': false},
        ]),
      );
    },
  );

  group('NotificationGroup.groupEpisodes', () {
    AppNotification airing(int id, int mediaId, int episode) =>
        AppNotification.fromJson({
          'id': id,
          'type': 'AIRING',
          'episode': episode,
          'createdAt': 1700000000 - id,
          'media': {
            'id': mediaId,
            'type': 'ANIME',
            'title': {'userPreferred': 'Show $mediaId'},
          },
        })!;
    final follow = AppNotification.fromJson({
      'id': 9,
      'type': 'FOLLOWING',
      'createdAt': 1700000000,
      'user': {'id': 1, 'name': 'alice'},
    })!;

    test('joins the episodes of a title and keeps the rest in order', () {
      final groups = NotificationGroup.groupEpisodes([
        airing(1, 10, 5),
        follow,
        airing(2, 20, 1),
        airing(3, 10, 4),
        airing(4, 10, 3),
      ]);

      expect(groups.map((g) => g.latest.id), [1, 9, 2]);
      expect(groups.first.items.map((n) => n.episode), [5, 4, 3]);
      expect(groups.first.episodeRange, (first: 3, last: 5));
      expect(groups[1].isGrouped, isFalse);
    });

    test(
      'has no range when an episode is missing, and is unread when any is',
      () {
        final group = NotificationGroup([
          airing(1, 10, 5),
          airing(2, 10, 3).copyWith(isUnread: true),
        ]);
        expect(group.episodeRange, isNull);
        expect(group.hasUnread, isTrue);
      },
    );
  });

  test('a notification of the forum knows its thread and comment', () {
    final reply = AppNotification.fromJson({
      'id': 3,
      'type': 'THREAD_COMMENT_REPLY',
      'commentId': 8,
      'thread': {'id': 14},
      'user': {'id': 20, 'name': 'hana'},
    })!;
    expect((reply.threadId, reply.commentId), (14, 8));
    final read = reply.copyWith(isUnread: true);
    expect((read.threadId, read.commentId), (14, 8));
    final like = AppNotification.fromJson({
      'id': 4,
      'type': 'THREAD_LIKE',
      'threadId': 14,
    })!;
    expect((like.threadId, like.commentId), (14, null));
  });
}

final AppLocalizations ptL10n = lookupAppLocalizations(const Locale('pt'));
