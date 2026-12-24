import 'dart:convert';

import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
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
}
