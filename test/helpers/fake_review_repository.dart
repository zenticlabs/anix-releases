import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/review_text.dart';

MediaReview sampleReview(int id, {String body = ''}) => MediaReview(
  id: id,
  summary: 'Summary $id',
  score: 92,
  likes: 229,
  votes: 270,
  createdAt: 1550850597,
  user: SocialUserSummary(id: 40 + id, name: 'author$id'),
  blocks: parseReviewHtml(body),
);

/// Answers from memory, two pages of one review each.
class FakeReviewRepository extends ReviewRepository {
  FakeReviewRepository() : super(graphqlService: AniListGraphqlService());

  String body = '<p>The text.</p>';

  /// What the next calls fail with.
  Exception? error;
  final List<(ReviewSort, int)> asked = [];
  final List<ReviewVote> sentVotes = [];

  @override
  Future<MediaReviewPage> getMediaReviews(
    int mediaId, {
    required ReviewSort sort,
    int page = 1,
    int perPage = 20,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    asked.add((sort, page));
    if (error case final error?) throw error;
    return MediaReviewPage(
      items: [sampleReview(sort.index * 10 + page)],
      hasNextPage: page < 2,
      currentPage: page,
    );
  }

  @override
  Future<MediaReview> getReview(int id, {bool forceRefresh = false}) async {
    if (error case final error?) throw error;
    return sampleReview(id, body: body);
  }

  @override
  Future<MediaReview> vote(
    MediaReview review,
    ReviewVote vote, {
    required int mediaId,
  }) async {
    sentVotes.add(vote);
    if (error case final error?) throw error;
    return review.withVote(vote);
  }
}
