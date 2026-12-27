import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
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

/// One as the list of the whole forum gives it: without its post.
ForumThread listedThread(
  int id, {
  Media? media,
  int replies = 7,
  Duration age = const Duration(days: 1),
}) {
  final created = DateTime.now().subtract(age).millisecondsSinceEpoch ~/ 1000;
  return ForumThread(
    id: id,
    title: 'Thread $id',
    user: SocialUserSummary(id: 40 + id, name: 'author$id'),
    replyCount: replies,
    createdAt: created,
    repliedAt: created + 60,
    categories: const [ForumCategory.anime, ForumCategory.news],
    media: media,
    lastReplier: SocialUserSummary(id: 70 + id, name: 'replier$id'),
    hasBody: false,
  );
}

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
  FakeForumRepository() : super(graphqlService: AniListGraphqlService());

  /// What the next calls fail with.
  Exception? error;
  List<ForumComment> comments = const [];
  final List<(ForumThreadSort, int)> asked = [];

  /// The whole forum, two pages when there is a second.
  List<ForumThread> threads = const [];
  List<ForumThread> secondPage = const [];
  List<ForumThread>? saved;
  final List<({ForumThreadSort sort, ForumCategory? category, String search})>
  searched = [];

  @override
  Future<ForumThreadPage> getThreads({
    ForumThreadSort sort = ForumThreadSort.recent,
    ForumCategory? category,
    String search = '',
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    searched.add((sort: sort, category: category, search: search));
    if (error case final error?) throw error;
    return ForumThreadPage(
      items: page == 1 ? threads : secondPage,
      hasNextPage: page == 1 && secondPage.isNotEmpty,
      currentPage: page,
    );
  }

  @override
  Future<ForumThreadPage?> savedThreads() async => saved == null
      ? null
      : ForumThreadPage(items: saved!, hasNextPage: false, currentPage: 1);

  /// What was posted, and the comment it answers.
  final List<(String, int?)> posted = [];

  @override
  Future<ForumComment> postComment(
    ForumThread thread,
    String text, {
    int? parentId,
  }) async {
    if (error case final error?) throw error;
    posted.add((text, parentId));
    final comment = ForumComment(
      id: 900 + posted.length,
      user: const SocialUserSummary(id: 3, name: 'User'),
      blocks: parseReviewHtml('<p>$text</p>'),
    );
    if (parentId != null) {
      comments = [
        for (final item in comments)
          item.id == parentId
              ? sampleComment(parentId, replies: [...item.replies, comment])
              : item,
      ];
    }
    return comment;
  }

  final List<int> deleted = [];

  @override
  Future<void> deleteComment(ForumThread thread, int id) async {
    if (error case final error?) throw error;
    deleted.add(id);
  }

  @override
  Future<List<ReviewBlock>> preview(String text) async =>
      parseReviewHtml('<p>Shown: $text</p>');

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
