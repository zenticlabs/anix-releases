import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/review_text.dart';

/// What the viewer said of a review.
enum ReviewVote {
  none('NO_VOTE'),
  liked('UP_VOTE'),
  disliked('DOWN_VOTE');

  const ReviewVote(this.apiValue);

  final String apiValue;

  static ReviewVote fromApi(String? value) =>
      values.firstWhere((v) => v.apiValue == value, orElse: () => none);
}

enum ReviewSort {
  mostLiked('RATING_DESC'),
  newest('ID_DESC');

  const ReviewSort(this.apiValue);

  final String apiValue;
}

/// Someone's review of a title. Lists bring it without the text ([blocks]).
class MediaReview {
  const MediaReview({
    required this.id,
    required this.summary,
    required this.score,
    required this.user,
    this.likes = 0,
    this.votes = 0,
    this.vote = ReviewVote.none,
    this.createdAt = 0,
    this.siteUrl,
    this.blocks = const [],
  });

  final int id;
  final String summary;

  /// What the author gave the title, 0–100 whatever their own system is.
  final int score;
  final SocialUserSummary user;

  /// Of [votes] people, how many liked the review.
  final int likes;
  final int votes;

  /// The viewer's own; only the review by itself brings it.
  final ReviewVote vote;
  final int createdAt;
  final String? siteUrl;

  /// The text, in the order it is read.
  final List<ReviewBlock> blocks;

  DateTime get createdDate =>
      DateTime.fromMillisecondsSinceEpoch(createdAt * 1000);

  factory MediaReview.fromJson(Map<String, dynamic> json) => MediaReview(
    id: json.integer('id'),
    summary: json.text('summary').trim(),
    score: json.integer('score'),
    user: SocialUserSummary.fromJson(json.object('user')),
    likes: json.integer('rating'),
    votes: json.integer('ratingAmount'),
    vote: ReviewVote.fromApi(json.textOrNull('userRating')),
    createdAt: json.integer('createdAt'),
    siteUrl: json.textOrNull('siteUrl'),
    blocks: parseReviewHtml(json.text('body')),
  );

  static MediaReview? tryParse(Map<String, dynamic> json) =>
      json.integer('id') > 0 ? MediaReview.fromJson(json) : null;

  /// This review once the viewer votes [next] in place of [vote].
  MediaReview withVote(ReviewVote next) {
    int liked(ReviewVote v) => v == ReviewVote.liked ? 1 : 0;
    int counted(ReviewVote v) => v == ReviewVote.none ? 0 : 1;
    return withNumbers(
      likes: likes - liked(vote) + liked(next),
      votes: votes - counted(vote) + counted(next),
      vote: next,
    );
  }

  MediaReview withNumbers({
    required int likes,
    required int votes,
    required ReviewVote vote,
  }) => MediaReview(
    id: id,
    summary: summary,
    score: score,
    user: user,
    likes: likes,
    votes: votes,
    vote: vote,
    createdAt: createdAt,
    siteUrl: siteUrl,
    blocks: blocks,
  );

  /// [reviews] with the numbers of this one brought up to date.
  List<MediaReview> updatedIn(List<MediaReview> reviews) => [
    for (final review in reviews)
      review.id == id
          ? review.withNumbers(likes: likes, votes: votes, vote: vote)
          : review,
  ];
}

typedef MediaReviewPage = AniListPage<MediaReview>;
