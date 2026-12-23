import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/review_text.dart';

ForumThread sampleThread(int id, {String body = '<p>The post.</p>'}) =>
    ForumThread(
      id: id,
      title: 'Thread $id',
      user: SocialUserSummary(id: 40 + id, name: 'author$id'),
      blocks: parseReviewHtml(body),
      replyCount: 7,
      createdAt: 1550850597,
      repliedAt: 1550850597,
    );

ForumComment sampleComment(
  int id, {
  List<ForumComment> replies = const [],
  String? body,
}) => ForumComment(
  id: id,
  user: SocialUserSummary(id: 40 + id, name: 'reader$id'),
  blocks: parseReviewHtml(body ?? '<p>Comment $id</p>'),
  likeCount: 3,
  createdAt: 1550850597,
  replies: replies,
);

/// Answers from memory, two pages of one thread each.
class FakeForumRepository extends ForumRepository {
  FakeForumRepository({super.isAvailable = true})
    : super(graphqlService: AniListGraphqlService());

  /// What the next calls fail with.
  Exception? error;
  List<ForumComment> comments = const [];
  final List<(ForumThreadSort, int)> asked = [];

  @override
  Future<ForumThread> getThread(int id) async {
    if (error case final error?) throw error;
    return sampleThread(id);
  }

  @override
  Future<ForumComment?> getConversation(int id) async =>
      comments.where((comment) => comment.id == id).firstOrNull;

  /// The comments whose like was sent.
  final List<int> liked = [];

  @override
  Future<ForumLike> toggleCommentLike(int commentId) async {
    liked.add(commentId);
    if (error case final error?) throw error;
    return (isLiked: true, count: 10);
  }

  @override
  Future<ForumThreadPage> getMediaThreads(
    int mediaId, {
    required ForumThreadSort sort,
    int page = 1,
    int perPage = 20,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    asked.add((sort, page));
    if (error case final error?) throw error;
    return ForumThreadPage(
      items: [sampleThread(sort.index * 10 + page)],
      hasNextPage: page < 2,
      currentPage: page,
    );
  }

  @override
  Future<ForumCommentPage> getComments(
    int threadId, {
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    if (error case final error?) throw error;
    return ForumCommentPage(
      items: comments,
      hasNextPage: false,
      currentPage: page,
    );
  }
}
