import 'dart:convert';

import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/forum_comment_rows.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _by(String name, {bool blocked = false}) => {
  'id': 1,
  'name': name,
  'isBlocked': blocked,
};

ForumRepository _answering(String field, List<Object> items) => ForumRepository(
  graphqlService: AniListGraphqlService(
    client: MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'Page': {
              'pageInfo': {'hasNextPage': true},
              field: items,
            },
          },
        }),
        200,
      ),
    ),
  ),
);

void main() {
  test('leaves out threads of adult titles and of blocked people', () async {
    Map<String, dynamic> thread(
      int id, {
      bool adult = false,
      bool blocked = false,
    }) => {
      'id': id,
      'title': 'Thread $id',
      'user': _by('someone', blocked: blocked),
      'mediaCategories': [
        {'id': 1, 'isAdult': false},
        {'id': 2, 'isAdult': adult},
      ],
    };
    final page = await _answering('threads', [
      thread(1),
      thread(2, adult: true),
      thread(3, blocked: true),
      <String, dynamic>{},
    ]).getMediaThreads(21, sort: ForumThreadSort.recent);
    expect([for (final thread in page.items) thread.id], [1]);
    expect(page.hasNextPage, isTrue);
  });

  test('answers follow what they answer, without blocked people', () async {
    Map<String, dynamic> comment(
      int id, {
      bool blocked = false,
      List<Object?>? answers,
    }) => {
      'id': id,
      'comment': '<p>Text $id</p>',
      'user': _by('someone', blocked: blocked),
      'childComments': answers,
    };
    final page = await _answering('threadComments', [
      comment(
        1,
        answers: [
          comment(2, answers: [comment(3)]),
          comment(4, blocked: true, answers: [comment(5)]),
          comment(6),
        ],
      ),
      comment(7),
    ]).getComments(9);
    expect(
      [
        for (final top in page.items)
          for (final row in ForumCommentRow.of(top))
            (row.comment.id, row.depth),
      ],
      [(1, 0), (2, 1), (3, 2), (6, 1), (7, 0)],
    );
  });

  test('a like is sent with its kind and told to the lists', () async {
    final sent = <Object?>[];
    final repository = ForumRepository(
      graphqlService: AniListGraphqlService(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sent.add(body['variables']);
          return http.Response(
            jsonEncode({
              'data': {
                'ToggleLikeV2': {'id': 1, 'isLiked': true, 'likeCount': 5},
              },
            }),
            200,
          );
        }),
      ),
    );
    final told = repository.changes.first;
    final thread = ForumThread.tryParse({'id': 1, 'title': 'T'})!;
    await repository.toggleThreadLike(thread);
    await repository.toggleCommentLike(8);
    expect(sent, [
      {'id': 1, 'type': 'THREAD'},
      {'id': 8, 'type': 'THREAD_COMMENT'},
    ]);
    final listed = (await told).updatedIn([thread]).single;
    expect((listed.isLiked, listed.likeCount), (true, 5));
  });

  /// Answers every request with [data] and keeps what was sent.
  ForumRepository recording(Map<String, Object?> data, List<Object?> sent) =>
      ForumRepository(
        graphqlService: AniListGraphqlService(
          client: MockClient((request) async {
            final body = jsonDecode(request.body) as Map<String, dynamic>;
            sent.add(body['variables']);
            return http.Response(jsonEncode({'data': data}), 200);
          }),
        ),
      );

  test('reads the whole forum, or part of it', () async {
    final sent = <Object?>[];
    final repository = recording({
      'Page': {
        'pageInfo': {'hasNextPage': true},
        'threads': [
          {
            'id': 1,
            'title': 'News',
            'isLocked': true,
            'replyCount': 3,
            'user': _by('someone'),
            'replyUser': {'id': 9, 'name': 'last'},
            'categories': [
              {'id': 1},
              {'id': 8},
              {'id': 999},
            ],
            'mediaCategories': [
              {'id': 21, 'bannerImage': 'https://i.example/b.png'},
            ],
          },
          {
            'id': 2,
            'title': 'Adult',
            'user': _by('someone'),
            'mediaCategories': [
              {'id': 2, 'isAdult': true},
            ],
          },
        ],
      },
    }, sent);
    final thread = (await repository.getThreads()).items.single;
    expect(thread.category, ForumCategory.news);
    expect(thread.categories, [ForumCategory.anime, ForumCategory.news]);
    expect(thread.lastReplier?.name, 'last');
    expect(thread.media?.bannerImage, 'https://i.example/b.png');
    expect((thread.isLocked, thread.hasBody), (true, false));

    await repository.getThreads(
      sort: ForumThreadSort.newest,
      category: ForumCategory.manga,
      search: 'calm',
      page: 2,
    );
    expect(sent, [
      {
        'page': 1,
        'perPage': 50,
        'sort': ['REPLIED_AT_DESC'],
      },
      {
        'page': 2,
        'perPage': 50,
        'sort': ['CREATED_AT_DESC'],
        'categoryId': 2,
        'search': 'calm',
      },
    ]);
  });

  test('posts and deletes, and tells the lists how many answers', () async {
    final sent = <Object?>[];
    final repository = recording({
      'SaveThreadComment': {'id': 5, 'comment': '<p>Hi</p>', 'user': _by('me')},
      'DeleteThreadComment': {'deleted': true},
    }, sent);
    final counts = <int>[];
    final listening = repository.changes.listen(
      (thread) => counts.add(thread.replyCount),
    );
    addTearDown(listening.cancel);
    final thread = ForumThread.tryParse({
      'id': 1,
      'title': 'T',
      'replyCount': 4,
    })!;
    expect((await repository.postComment(thread, ' Hi ')).id, 5);
    await repository.postComment(thread, 'Hi', parentId: 8);
    await repository.deleteComment(thread, 5);
    await pumpEventQueue();
    expect(counts, [5, 5, 3]);
    expect(sent, [
      {'threadId': 1, 'comment': 'Hi'},
      {'threadId': 1, 'comment': 'Hi', 'parentId': 8},
      {'id': 5},
    ]);
    await expectLater(repository.postComment(thread, '  '), throwsException);
    expect(sent, hasLength(3));
  });

  test('a post AniList refuses is an error', () async {
    final repository = recording({
      'SaveThreadComment': null,
      'DeleteThreadComment': {'deleted': false},
    }, []);
    final thread = ForumThread.tryParse({'id': 1, 'title': 'T'})!;
    await expectLater(repository.postComment(thread, 'Hi'), throwsException);
    await expectLater(repository.deleteComment(thread, 5), throwsException);
  });

  test('follows a thread, lists the followed ones, orders comments', () async {
    final sent = <Object?>[];
    final repository = recording({
      'ToggleThreadSubscription': {'id': 1, 'isSubscribed': true},
      'Page': {
        'threads': [
          {'id': 1, 'title': 'T', 'user': _by('a'), 'isSubscribed': true},
        ],
        'threadComments': <Object>[],
      },
    }, sent);
    final told = repository.follows.first;
    expect(await repository.setFollowed(1, isFollowed: true), isTrue);
    expect(await told, (threadId: 1, isFollowed: true));
    final page = await repository.getThreads(onlyFollowed: true);
    expect(page.items.single.isFollowed, isTrue);
    await repository.getComments(1, sort: ForumCommentSort.newest);
    expect(sent, [
      {'id': 1, 'subscribe': true},
      {
        'page': 1,
        'perPage': 50,
        'sort': ['REPLIED_AT_DESC'],
        'subscribed': true,
      },
      {
        'threadId': 1,
        'page': 1,
        'perPage': 25,
        'sort': ['ID_DESC'],
      },
    ]);
  });

  test('a comment deleted since is no error, a thread says so', () async {
    final repository = ForumRepository(
      graphqlService: AniListGraphqlService(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'errors': [
                {'message': 'Not Found.', 'status': 404},
              ],
              'data': null,
            }),
            404,
          ),
        ),
      ),
    );
    expect(await repository.getConversation(5), isNull);
    await expectLater(
      repository.getThread(5),
      throwsA(
        isA<AniListException>().having(
          (e) => e.code,
          'code',
          AniListErrorCode.threadNotFound,
        ),
      ),
    );
  });
}
