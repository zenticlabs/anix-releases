import 'dart:async';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/queries/forum_queries.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// What people discuss about a title on AniList's forum.
class ForumRepository {
  ForumRepository({
    required AniListGraphqlService graphqlService,
    this._accountOptions,
    this.isAvailable = !AppConfig.isPlayStore,
  }) : _graphql = graphqlService;

  final AniListGraphqlService _graphql;
  final AccountOptionsRepository? _accountOptions;

  final _changes = StreamController<ForumThread>.broadcast();

  /// Threads the viewer liked or no longer does, once AniList accepted it.
  Stream<ForumThread> get changes => _changes.stream;

  /// The Google Play build has no forum: its policy asks for in-app reports,
  /// which AniList's API doesn't take.
  final bool isAvailable;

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
    return ForumThreadPage.fromJson(
      data['Page'],
      field: 'threads',
      page: page,
      parse: _visibleThread,
    );
  }

  ForumThread? _visibleThread(Map<String, dynamic> json) {
    final thread = ForumThread.tryParse(json);
    if (thread == null) return null;
    return thread.isAdult && !_accountOptions.showsAdult ? null : thread;
  }

  Future<ForumThread> getThread(int id) async {
    final data = await _graphql.query(
      ForumQueries.threadQuery,
      variables: {'id': id},
      cacheTtl: const Duration(minutes: 5),
    );
    return _visibleThread(data.object('Thread')) ??
        (throw const AniListException(AniListErrorCode.threadNotFound));
  }

  /// The conversation the comment with that [id] is in; null when it is gone
  /// or by someone blocked.
  Future<ForumComment?> getConversation(int id) async {
    final data = await _graphql.query(
      ForumQueries.commentQuery,
      variables: {'id': id},
      cacheTtl: const Duration(minutes: 2),
    );
    final comment = data.objects('ThreadComment').firstOrNull;
    return comment == null ? null : ForumComment.tryParse(comment);
  }

  /// The comments of a thread, oldest first, each with its answers.
  Future<ForumCommentPage> getComments(
    int threadId, {
    int page = 1,
    int perPage = 25,
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    final data = await _graphql.query(
      ForumQueries.threadCommentsQuery,
      variables: {'threadId': threadId, 'page': page, 'perPage': perPage},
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
