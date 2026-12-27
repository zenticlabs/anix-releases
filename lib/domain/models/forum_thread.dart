import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/review_text.dart';

enum ForumThreadSort {
  recent('REPLIED_AT_DESC'),
  newest('CREATED_AT_DESC'),
  mostReplied('REPLY_COUNT_DESC');

  const ForumThreadSort(this.apiValue);

  final String apiValue;
}

/// Whether the viewer likes a post, and how many people do.
typedef ForumLike = ({bool isLiked, int count});

extension ForumLikeToggle on ForumLike {
  ForumLike get toggled {
    final next = count + (isLiked ? -1 : 1);
    return (isLiked: !isLiked, count: next < 0 ? 0 : next);
  }
}

/// A discussion on AniList's forum, with its opening post.
class ForumThread {
  const ForumThread({
    required this.id,
    required this.title,
    required this.user,
    this.blocks = const [],
    this.replyCount = 0,
    this.createdAt = 0,
    this.repliedAt = 0,
    this.siteUrl,
    this.isAdult = false,
    this.isLiked = false,
    this.likeCount = 0,
    this.isLocked = false,
    this.categories = const [],
    this.media,
    this.lastReplier,
    this.hasBody = true,
  });

  ForumThread._fromJson(Map<String, dynamic> json)
    : id = json.integer('id'),
      title = json.text('title').trim(),
      user = SocialUserSummary.fromJson(json.object('user')),
      blocks = parseReviewHtml(json.text('body')),
      replyCount = json.integer('replyCount'),
      createdAt = json.integer('createdAt'),
      repliedAt = json.integer('repliedAt'),
      siteUrl = json.textOrNull('siteUrl'),
      isLiked = json.flag('isLiked'),
      likeCount = json.integer('likeCount'),
      isAdult = json
          .objects('mediaCategories')
          .any((media) => media.flag('isAdult')),
      isLocked = json.flag('isLocked'),
      categories = [
        for (final category in json.objects('categories'))
          ?ForumCategory.fromId(category.integer('id')),
      ],
      media = json.objects('mediaCategories').map(Media.fromJson).firstOrNull,
      lastReplier = json.object('replyUser').integer('id') > 0
          ? SocialUserSummary.fromJson(json.object('replyUser'))
          : null,
      hasBody = json.containsKey('body');

  final int id;
  final String title;
  final SocialUserSummary user;

  /// The opening post.
  final List<ReviewBlock> blocks;
  final int replyCount;
  final int createdAt;

  /// When the last comment came; the thread's own date without any.
  final int repliedAt;
  final String? siteUrl;

  /// Whether it is about an adult title (AniList marks no thread as adult).
  final bool isAdult;

  /// Whether the viewer likes the opening post.
  final bool isLiked;
  final int likeCount;

  /// Whether it takes no more comments.
  final bool isLocked;
  final List<ForumCategory> categories;

  /// The first title it is about: only what its picture needs.
  final Media? media;

  /// Who wrote the last comment; the author without any.
  final SocialUserSummary? lastReplier;

  /// Whether [blocks] came: the lists of the whole forum leave the post out.
  final bool hasBody;

  /// What tells it best: nearly every thread is also in Anime or Manga.
  ForumCategory? get category =>
      categories
          .where((c) => c != ForumCategory.anime && c != ForumCategory.manga)
          .firstOrNull ??
      categories.firstOrNull;

  /// Its page on AniList's site, and that of one of its comments.
  String get address => 'https://anilist.co/forum/thread/$id';
  String commentAddress(int commentId) => '$address/comment/$commentId';

  static final RegExp _partInTitle = RegExp(
    r'\b(?:episodes?|chapters?)\s+(\d+)(?:\s*[-–]\s*(\d+))?\s+discussion',
    caseSensitive: false,
  );

  /// The episodes or chapters it is about, when it is one of the
  /// discussions AniList opens for each ("… - Episode 10 Discussion").
  ({int from, int? to})? get part {
    final match = _partInTitle.firstMatch(title);
    final from = int.tryParse(match?[1] ?? '');
    if (from == null) return null;
    return (from: from, to: int.tryParse(match?[2] ?? ''));
  }

  /// Null for what can't be shown, or was started by someone the viewer
  /// blocked.
  static ForumThread? tryParse(Map<String, dynamic> json) {
    if (json.integer('id') <= 0 || _isByBlocked(json)) return null;
    final thread = ForumThread._fromJson(json);
    return thread.title.isEmpty ? null : thread;
  }

  ForumThread withLike(ForumLike like) => _with(like, replyCount);

  ForumThread withReplyCount(int count) =>
      _with((isLiked: isLiked, count: likeCount), count < 0 ? 0 : count);

  ForumThread _with(ForumLike like, int replyCount) => ForumThread(
    id: id,
    title: title,
    user: user,
    blocks: blocks,
    replyCount: replyCount,
    createdAt: createdAt,
    repliedAt: repliedAt,
    siteUrl: siteUrl,
    isAdult: isAdult,
    isLiked: like.isLiked,
    likeCount: like.count,
    isLocked: isLocked,
    categories: categories,
    media: media,
    lastReplier: lastReplier,
    hasBody: hasBody,
  );

  /// [threads] with the likes and answers of this one brought up to date.
  List<ForumThread> updatedIn(List<ForumThread> threads) => [
    for (final thread in threads)
      thread.id == id
          ? thread._with((isLiked: isLiked, count: likeCount), replyCount)
          : thread,
  ];
}

/// A comment of a thread and the answers to it.
class ForumComment {
  const ForumComment({
    required this.id,
    required this.user,
    this.blocks = const [],
    this.isLiked = false,
    this.likeCount = 0,
    this.createdAt = 0,
    this.replies = const [],
  });

  final int id;
  final SocialUserSummary user;
  final List<ReviewBlock> blocks;
  final bool isLiked;
  final int likeCount;
  final int createdAt;
  final List<ForumComment> replies;

  /// This comment with [like] on the one with that [id]: itself or an answer.
  ForumComment withLike(int id, ForumLike like) => ForumComment(
    id: this.id,
    user: user,
    blocks: blocks,
    isLiked: id == this.id ? like.isLiked : isLiked,
    likeCount: id == this.id ? like.count : likeCount,
    createdAt: createdAt,
    replies: [for (final reply in replies) reply.withLike(id, like)],
  );

  /// This comment without the answer with that [id], nor what answers it.
  ForumComment without(int id) => ForumComment(
    id: this.id,
    user: user,
    blocks: blocks,
    isLiked: isLiked,
    likeCount: likeCount,
    createdAt: createdAt,
    replies: [
      for (final reply in replies)
        if (reply.id != id) reply.without(id),
    ],
  );

  /// Null for an empty one, or one by someone the viewer blocked: what was
  /// answered to it goes too, since it would make no sense alone.
  static ForumComment? tryParse(Map<String, dynamic> json) {
    if (json.integer('id') <= 0 || _isByBlocked(json)) return null;
    final comment = ForumComment(
      id: json.integer('id'),
      user: SocialUserSummary.fromJson(json.object('user')),
      blocks: parseReviewHtml(json.text('comment')),
      isLiked: json.flag('isLiked'),
      likeCount: json.integer('likeCount'),
      createdAt: json.integer('createdAt'),
      replies: [
        for (final reply in json.objects('childComments')) ?tryParse(reply),
      ],
    );
    return comment.blocks.isEmpty && comment.replies.isEmpty ? null : comment;
  }
}

bool _isByBlocked(Map<String, dynamic> json) =>
    json.object('user').flag('isBlocked');

typedef ForumThreadPage = AniListPage<ForumThread>;
typedef ForumCommentPage = AniListPage<ForumComment>;
