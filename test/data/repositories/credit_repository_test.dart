import 'dart:convert';

import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

CreditRepository _answering(Map<String, Object> data, [List<Object?>? sent]) =>
    CreditRepository(
      graphqlService: AniListGraphqlService(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sent?.add(body['variables']);
          return http.Response(jsonEncode({'data': data}), 200);
        }),
      ),
    );

void main() {
  test('reads a page of characters and of staff', () async {
    Map<String, Object> media(String field) => {
      'Media': {
        field: {
          'pageInfo': {'hasNextPage': true},
          'edges': [
            {
              'role': 'MAIN',
              'node': {
                'id': 7,
                'name': {'full': 'Someone'},
              },
            },
          ],
        },
      },
    };
    final characters = await _answering(
      media('characters'),
    ).getMediaCharacters(1);
    expect(characters.items.single.name, 'Someone');
    expect(characters.hasNextPage, isTrue);
    final staff = await _answering(media('staff')).getMediaStaff(1, page: 2);
    expect(staff.items.single.role, 'MAIN');
  });

  test('a studio brings its titles, without adult ones', () async {
    final sent = <Object?>[];
    final page = await _answering({
      'Studio': {
        'media': {
          'pageInfo': {'hasNextPage': false},
          'nodes': [
            {'id': 1, 'isAdult': false},
            {'id': 2, 'isAdult': true},
          ],
        },
      },
    }, sent).getStudioTitles(11, sort: 'SCORE_DESC');
    expect([for (final media in page.items) media.id], [1]);
    expect(sent.single, {
      'id': 11,
      'page': 1,
      'sort': ['SCORE_DESC'],
    });
  });
}
