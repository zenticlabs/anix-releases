import 'dart:async';

import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/forum_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/json_reading.dart';
import 'package:anix/domain/utils/review_text.dart';

/// AniList's forum: all of it, or what people discuss about a title.
class ForumRepository {
  ForumRepository({
    required AniListGraphqlService graphqlService,
    this._accountOptions,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AccountOptionsRepository? _accountOptions;

  final _changes = StreamController<ForumThread>.broadcast();

  /// Threads the viewer liked or answered, or no longer does, once AniList
  /// accepted it.
  Stream<ForumThread> get changes => _changes.stream;

  final _follows = StreamController<ForumFollow>.broadcast();

  /// Threads the viewer follows now, or no longer does, once AniList accepted
  /// it.
  Stream<ForumFollow> get follows => _follows.stream;

  /// The threads of the whole forum.
  Future<ForumThreadPage> getThreads({
    ForumThreadSort sort = ForumThreadSort.recent,
    ForumCategory? category,
    String search = '',
    bool onlyFollowed = false,
    int page = 1,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      ForumQueries.threadsQuery,
      variables: {
        ..._threadsVariables(sort, category, search, page),
        if (onlyFollowed) 'subscribed': true,
      },
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return _threadsPage(data, page);
  }

  /// The threads the forum opened with last time, if any.
  Future<ForumThreadPage?> savedThreads() async {
    final data = await _graphql.readSaved(
      ForumQueries.threadsQuery,
      variables: _threadsVariables(ForumThreadSort.recent, null, '', 1),
    );
    return data == null ? null : _threadsPage(data, 1);
  }

  /// Enough for the episodes on top (`ForumFront`) without asking again.
  static const int _threadsPerPage = 50;

  static Map<String, dynamic> _threadsVariables(
    ForumThreadSort sort,
    ForumCategory? category,
    String search,
    int page,
  ) => {
    'page': page,
    'perPage': _threadsPerPage,
    'sort': [sort.apiValue],
    'categoryId': ?category?.id,
    if (search.isNotEmpty) 'search': search,
  };

  ForumThreadPage _threadsPage(Map<String, dynamic> data, int page) =>
      ForumThreadPage.fromJson(
        data['Page'],
        field: 'threads',
        page: page,
        parse: (json) => _visibleThread(json, isListed: true),
      );

  /// Threads about adult titles only come to accounts that show those.
  Future<ForumThreadPage> getMediaThreads(
    int mediaId, {
    required ForumThreadSort sort,
    int page = 1,
    int perPage = 20,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      ForumQueries.mediaThreadsQuery,
      variables: {
        'mediaId': mediaId,
        'page': page,
        'perPage': perPage,
        'sort': [sort.apiValue],
      },
      cacheTtl: const Duration(minutes: 5),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return _threadsPage(data, page);
  }

  ForumThread? _visibleThread(
    Map<String, dynamic> json, {
    bool isListed = false,
  }) {
    final thread = ForumThread.tryParse(json, isListed: isListed);
    if (thread == null) return null;
    return thread.isAdult && !_accountOptions.showsAdult ? null : thread;
  }

  Future<ForumThread> getThread(int id) async {
    final data = await _unlessGone(
      _graphql.query(
        ForumQueries.threadQuery,
        variables: {'id': id},
        cacheTtl: const Duration(minutes: 5),
      ),
    );
    return _visibleThread(data.object('Thread')) ??
        (throw const AniListException(AniListErrorCode.threadNotFound));
  }

  /// Nothing in place of what was deleted, which AniList answers with a 404.
  Future<Map<String, dynamic>> _unlessGone(
    Future<Map<String, dynamic>> reading,
  ) async {
    try {
      return await reading;
    } on AniListException catch (e) {
      if (e.statusCode != 404) rethrow;
      return const {};
    }
  }

  /// The conversation the comment with that [id] is in; null when it is gone
  /// or by someone blocked.
  Future<ForumComment?> getConversation(int id) async {
    final data = await _unlessGone(
      _graphql.query(
        ForumQueries.commentQuery,
        variables: {'id': id},
        cacheTtl: const Duration(minutes: 2),
      ),
    );
    final comment = data.objects('ThreadComment').firstOrNull;
    return comment == null ? null : ForumComment.tryParse(comment);
  }

  /// The comments of a thread, each with its answers.
  Future<ForumCommentPage> getComments(
    int threadId, {
    ForumCommentSort sort = ForumCommentSort.oldest,
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      ForumQueries.threadCommentsQuery,
      variables: {
        'threadId': threadId,
        'page': page,
        'perPage': perPage,
        'sort': [sort.apiValue],
      },
      cacheTtl: const Duration(minutes: 2),
      forceRefresh: forceRefresh,
      optional: optional,
    );
    return ForumCommentPage.fromJson(
      data['Page'],
      field: 'threadComments',
      page: page,
      parse: ForumComment.tryParse,
    );
  }

  /// Comments on [thread], or answers its comment with the id [parentId].
  Future<ForumComment> postComment(
    ForumThread thread,
    String text, {
    int? parentId,
  }) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      throw const AniListException(AniListErrorCode.replyEmpty);
    }
    final data = await _graphql.query(
      ForumQueries.saveCommentMutation,
      variables: {
        'threadId': thread.id,
        'comment': cleaned,
        'parentId': ?parentId,
      },
    );
    _graphql.invalidateCache();
    final saved = data.objectOrNull('SaveThreadComment');
    final comment = saved == null ? null : ForumComment.tryParse(saved);
    if (comment == null) {
      throw const AniListException(AniListErrorCode.replyPostFailed);
    }
    _changes.add(thread.withReplyCount(thread.replyCount + 1));
    return comment;
  }

  /// Deletes the viewer's comment with that [id].
  Future<void> deleteComment(ForumThread thread, int id) async {
    final data = await _graphql.query(
      ForumQueries.deleteCommentMutation,
      variables: {'id': id},
    );
    _graphql.invalidateCache();
    if (!data.object('DeleteThreadComment').flag('deleted')) {
      throw const AniListException(AniListErrorCode.deleteReplyFailed);
    }
    _changes.add(thread.withReplyCount(thread.replyCount - 1));
  }

  /// [text] as AniList will show it.
  Future<List<ReviewBlock>> preview(String text) async {
    final data = await _graphql.query(
      ForumQueries.previewQuery,
      variables: {'text': text.trim()},
      cacheTtl: const Duration(minutes: 5),
      publicData: true,
    );
    return parseReviewHtml(data.object('Markdown').text('html'));
  }

  /// Follows the thread with that [id], or no longer does; returns what
  /// AniList kept.
  Future<bool> setFollowed(int id, {required bool isFollowed}) async {
    final data = await _graphql.query(
      ForumQueries.toggleFollowMutation,
      variables: {'id': id, 'subscribe': isFollowed},
    );
    _graphql.invalidateCache();
    final json = data.objectOrNull('ToggleThreadSubscription');
    if (json == null) {
      throw const AniListException(AniListErrorCode.followThreadFailed);
    }
    final kept = json.flag('isSubscribed', fallback: isFollowed);
    _follows.add((threadId: id, isFollowed: kept));
    return kept;
  }

  /// Likes the opening post of [thread], or takes the like back.
  Future<ForumLike> toggleThreadLike(ForumThread thread) async {
    final like = await _toggleLike(
      thread.id,
      'THREAD',
      AniListErrorCode.likeActivityFailed,
    );
    _changes.add(thread.withLike(like));
    return like;
  }

  Future<ForumLike> toggleCommentLike(int commentId) => _toggleLike(
    commentId,
    'THREAD_COMMENT',
    AniListErrorCode.likeReplyFailed,
  );

  Future<ForumLike> _toggleLike(
    int id,
    String type,
    AniListErrorCode failure,
  ) async {
    final data = await _graphql.query(
      ForumQueries.toggleLikeMutation,
      variables: {'id': id, 'type': type},
    );
    _graphql.invalidateCache();
    final json = data.objectOrNull('ToggleLikeV2');
    if (json == null) throw AniListException(failure);
    return (isLiked: json.flag('isLiked'), count: json.integer('likeCount'));
  }
}
