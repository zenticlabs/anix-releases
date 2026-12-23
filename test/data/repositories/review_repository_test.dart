import 'dart:convert';

import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('reads a page, votes and tells who shows the review', () async {
    final sent = <Map<String, dynamic>>[];
    final review = {
      'id': 7,
      'summary': ' Great ',
      'score': 92,
      'rating': 10,
      'ratingAmount': 12,
      'user': {'id': 3, 'name': 'ana'},
    };
    final repository = ReviewRepository(
      graphqlService: AniListGraphqlService(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          sent.add(body['variables'] as Map<String, dynamic>);
          final document = body['query'] as String;
          return http.Response(
            jsonEncode({
              'data': document.contains('RateReview')
                  ? {
                      'RateReview': {
                        'id': 7,
                        'rating': 15,
                        'ratingAmount': 17,
                        'userRating': 'UP_VOTE',
                      },
                    }
                  : {
                      'Page': {
                        'pageInfo': {'hasNextPage': true},
                        'reviews': [review, <String, dynamic>{}],
                      },
                    },
            }),
            200,
          );
        }),
      ),
    );

    final page = await repository.getMediaReviews(1, sort: ReviewSort.newest);
    expect(page.items.single.summary, 'Great');
    expect(page.hasNextPage, isTrue);
    expect(sent.single['sort'], ['ID_DESC']);

    final told = repository.changes.first;
    final voted = await repository.vote(
      page.items.single,
      ReviewVote.liked,
      mediaId: 1,
    );
    expect(sent.last, {'id': 7, 'rating': 'UP_VOTE'});
    expect((voted.likes, voted.votes, voted.vote), (15, 17, ReviewVote.liked));
    expect((await told).id, 7);

    // The vote made the cached page old.
    await repository.getMediaReviews(1, sort: ReviewSort.newest);
    expect(sent, hasLength(3));
  });
}
