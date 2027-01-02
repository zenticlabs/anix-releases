import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:anix/data/services/anix_forum_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/pairing_link_service.dart';
import 'package:anix/domain/models/anilist_page.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/utils/json_reading.dart';

enum AniXForumChange {
  /// Threads came or went.
  threads,

  /// Only what the viewer has seen of their own.
  seen,
}

/// AniX's own forum: suggestions, problems, questions and criticism of the app.
///
/// There is no sign-in: the first time the account writes or votes, the phone
/// makes a random key and keeps it; only that key opens what was written with
/// it. The name and picture go with each post.
///
/// A phone paired with a one-time code speaks for AniX instead, while the
/// account that paired it is signed in: it uses another key, and no name or
/// picture ever leaves it.
class AniXForumRepository {
  AniXForumRepository({
    required this._service,
    required this._storage,
    this._links = const PairingLinkService(),
  });

  final AniXForumService _service;
  final PairingLinkService _links;
  final AuthStorageService _storage;

  /// The server takes pictures only from there.
  static const String _pictures = 'https://s4.anilist.co/';

  bool get isAvailable => _service.isAvailable;

  final _updates = StreamController<AniXThread>.broadcast();
  final _changes = StreamController<AniXForumChange>.broadcast();

  /// Threads as the viewer just left them.
  Stream<AniXThread> get updates => _updates.stream;

  /// What the viewer did that the lists have to be loaded again for.
  Stream<AniXForumChange> get changes => _changes.stream;

  Future<String?>? _savedKey;

  /// The account's key on this phone; null for a guest or before the first
  /// use, and while the phone can't read it.
  Future<String?> _key() async {
    try {
      final userId = await _storage.getUserId();
      if (userId == null) return null;
      return await _storage.getForumTeamKey(userId) ??
          await _storage.getForumKey(userId);
    } catch (_) {
      return null;
    }
  }

  Future<String?> _teamKey() async {
    final userId = await _storage.getUserId();
    return userId == null ? null : _storage.getForumTeamKey(userId);
  }

  /// Whether this phone speaks for AniX. While it can't tell, nothing is
  /// written either ([_keyToWrite]).
  Future<bool> isTeam() async {
    try {
      return await _teamKey() != null;
    } catch (_) {
      return false;
    }
  }

  /// The key, made now when there is none. A phone that fails to read one
  /// must not make another: the person would lose what they wrote.
  Future<String> _keyToWrite() async {
    try {
      final key = await (_savedKey ??= _readOrMakeKey());
      if (key != null) return key;
    } catch (_) {
      // Answered below.
    } finally {
      _savedKey = null;
    }
    throw const AniXForumException(AniXForumErrorCode.keyNotSaved);
  }

  Future<String?> _readOrMakeKey() async {
    final userId = await _storage.getUserId();
    if (userId == null) return null;
    final saved =
        await _storage.getForumTeamKey(userId) ??
        await _storage.getForumKey(userId);
    if (saved != null) return saved;
    final key = _newKey();
    await _storage.saveForumKey(userId, key);
    return key;
  }

  static String _newKey() {
    final random = Random.secure();
    return base64Url
        .encode([for (var i = 0; i < 32; i++) random.nextInt(256)])
        .replaceAll('=', '');
  }

  Future<Map<String, dynamic>> _read(String path) async =>
      _service.send('GET', path, key: await _key());

  Future<Map<String, dynamic>> _write(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async => _service.send(method, path, key: await _keyToWrite(), body: body);

  Future<AniXForumHome> getHome() async =>
      AniXForumHome.fromJson(await _read('home'));

  Future<AniXThreadPage> getThreads(AniXThreadType type, {int page = 1}) async {
    final json = await _read('threads?type=${type.name}&page=$page');
    return AniXThreadPage(
      items: aniXThreads(json, 'items'),
      hasNextPage: json.flag('hasNextPage'),
      currentPage: page,
    );
  }

  Future<AniXThreadPosts> getThread(int id, {int page = 1}) async {
    final json = await _read('threads/$id?page=$page');
    final thread = AniXThread.tryParse(json);
    if (thread == null) {
      throw const AniXForumException(AniXForumErrorCode.unavailable);
    }
    return (
      thread: thread,
      posts: AniListPage<AniXPost>(
        items: [
          for (final post in json.objects('posts')) ?AniXPost.tryParse(post),
        ],
        hasNextPage: json.flag('hasNextPage'),
        currentPage: page,
      ),
    );
  }

  Future<List<AniXThread>> getMine() async {
    final key = await _key();
    if (key == null) return const [];
    return aniXThreads(await _service.send('GET', 'mine', key: key), 'items');
  }

  /// What is new for the viewer, and the announcements after the one numbered
  /// [after]; without it, only the newest.
  Future<AniXForumNews> getNews({int? after}) async {
    final json = await _read(after == null ? 'news' : 'news?after=$after');
    return (
      threads: aniXThreads(json, 'items'),
      announcements: aniXAnnouncements(json, 'announcements'),
      waiting: json.integer('waiting'),
    );
  }

  Future<AniListPage<AniXAnnouncement>> getAnnouncements({int page = 1}) async {
    final json = await _read('announcements?page=$page');
    return AniListPage(
      items: aniXAnnouncements(json, 'items'),
      hasNextPage: json.flag('hasNextPage'),
      currentPage: page,
    );
  }

  /// Tells everyone as AniX or, with the [id] of one, corrects it.
  Future<void> announce(
    Map<String, AniXAnnouncementText> texts, {
    int? id,
  }) async {
    await _write(
      id == null ? 'POST' : 'PUT',
      id == null ? 'announcements' : 'announcements/$id',
      {
        'texts': {
          for (final MapEntry(key: language, value: one) in texts.entries)
            language: {'title': one.title, 'text': one.text},
        },
      },
    );
    _changes.add(AniXForumChange.threads);
  }

  Future<void> deleteAnnouncement(int id) async {
    await _write('DELETE', 'announcements/$id');
    _changes.add(AniXForumChange.threads);
  }

  /// The newest announcement seen in the app.
  Future<int> getSeenAnnouncement() => _storage.getSeenAnnouncement();

  Future<void> markAnnouncementSeen(int id) async {
    if (id > await getSeenAnnouncement()) {
      await _storage.saveSeenAnnouncement(id);
    }
  }

  Future<bool> isGuideSeen() => _storage.getForumGuideSeen();

  Future<void> markGuideSeen() => _storage.saveForumGuideSeen();

  /// Sends [draft] and answers the new thread's id.
  Future<int> startThread(AniXDraft draft, {String? avatarUrl}) async {
    final json = await _write('POST', 'threads', {
      'type': draft.type.name,
      'private': draft.isPrivate,
      'title': draft.title,
      'text': draft.text,
      ...await _author(avatarUrl),
    });
    _changes.add(AniXForumChange.threads);
    return json.integer('id');
  }

  Future<void> reply(
    int threadId,
    String text, {
    int? parentId,
    String? avatarUrl,
  }) async {
    await _write('POST', 'threads/$threadId/posts', {
      'text': text,
      'parent': ?parentId,
      ...await _author(avatarUrl),
    });
  }

  Future<Map<String, Object?>> _author(String? avatarUrl) async {
    try {
      if (await _teamKey() != null) return const {};
    } catch (_) {
      // Not knowing who speaks, nobody is named.
      throw const AniXForumException(AniXForumErrorCode.keyNotSaved);
    }
    return {
      'name': await _storage.getUsername(),
      if (avatarUrl != null && avatarUrl.startsWith(_pictures))
        'avatar': avatarUrl,
    };
  }

  Future<void> markSeen(int threadId) async {
    await _write('POST', 'threads/$threadId/seen');
    _changes.add(AniXForumChange.seen);
  }

  Future<AniXThread> setVote(AniXThread thread, {required bool isVoted}) async {
    final json = await _write(
      isVoted ? 'PUT' : 'DELETE',
      'threads/${thread.id}/vote',
    );
    final voted = thread.withVote(
      isVoted: isVoted,
      votes: json.integer('votes'),
    );
    _updates.add(voted);
    return voted;
  }

  /// Answers how many like it now.
  Future<int> setLike(int postId, {required bool isLiked}) async {
    final json = await _write(isLiked ? 'PUT' : 'DELETE', 'posts/$postId/like');
    return json.integer('likes');
  }

  /// About the thread, or one of its replies.
  static String _target(int threadId, int? postId) =>
      postId == null ? 'threads/$threadId' : 'posts/$postId';

  Future<void> report(
    int threadId,
    AniXReportReason reason, {
    int? postId,
  }) async {
    await _write('POST', '${_target(threadId, postId)}/report', {
      'reason': reason.name,
    });
  }

  /// Hides from the viewer all that its author writes.
  Future<void> blockAuthor(int threadId, {int? postId}) async {
    await _write('POST', '${_target(threadId, postId)}/block');
    _changes.add(AniXForumChange.threads);
  }

  Future<List<AniXBlock>> getBlocked() async {
    final key = await _key();
    if (key == null) return const [];
    final answer = await _service.send('GET', 'blocks', key: key);
    return [
      for (final json in answer.objects('items'))
        (
          id: json.integer('id'),
          name: json.text('name'),
          avatarUrl: json.textOrNull('avatar'),
        ),
    ];
  }

  Future<void> unblock(int blockId) async {
    await _write('DELETE', 'blocks/$blockId');
    _changes.add(AniXForumChange.threads);
  }

  Future<void> deleteThread(int threadId) async {
    await _write('DELETE', 'threads/$threadId');
    _changes.add(AniXForumChange.threads);
  }

  Future<void> deletePost(int postId) async {
    await _write('DELETE', 'posts/$postId');
    _changes.add(AniXForumChange.threads);
  }

  /// Erases all this phone wrote and voted, then forgets its key.
  Future<void> eraseAll() async {
    final userId = await _storage.getUserId();
    if (userId == null || await isTeam()) return;
    final key = await _storage.getForumKey(userId);
    if (key == null) return;
    await _service.send('DELETE', 'me', key: key);
    await _storage.saveForumKey(userId, null);
    _changes.add(AniXForumChange.threads);
  }

  /// The last code the server answered about: the link that opened the app
  /// comes again with each account.
  String? _usedCode;

  /// The codes of the QRs opened in the app.
  Stream<String> get pairingCodes =>
      _links.codes.where((code) => isAvailable && code != _usedCode);

  /// Makes this phone speak for AniX, with the [code] of a QR.
  Future<void> pair(String code) async {
    final userId = await _storage.getUserId();
    if (userId == null) return;
    // A key the forum never saw: one that wrote would tie AniX to a name.
    final key = _newKey();
    try {
      await _service.send('POST', 'pair', key: key, body: {'code': code});
    } on AniXForumException catch (e) {
      if (e.code != AniXForumErrorCode.notFound) rethrow;
      _usedCode = code;
      throw const AniXForumException(AniXForumErrorCode.codeExpired);
    }
    _usedCode = code;
    try {
      await _storage.saveForumTeamKey(userId, key);
    } catch (_) {
      throw const AniXForumException(AniXForumErrorCode.keyNotSaved);
    }
    _changes.add(AniXForumChange.threads);
  }

  /// Back to being anyone's phone. What AniX answered stays.
  Future<void> stopModerating() async {
    final userId = await _storage.getUserId();
    final key = await _teamKey();
    if (userId == null || key == null) return;
    await _service.send('DELETE', 'me', key: key);
    await _storage.saveForumTeamKey(userId, null);
    _changes.add(AniXForumChange.threads);
  }

  Future<List<AniXQueueItem>> getQueue() async => [
    for (final item in (await _read('queue')).objects('items'))
      ?AniXQueueItem.tryParse(item),
  ];

  /// What AniX decides about a thread or one of its replies ([postId]).
  Future<void> _decide(
    String method,
    int threadId,
    int? postId, {
    String action = '',
    Map<String, Object?>? body,
  }) async {
    await _write(method, '${_target(threadId, postId)}$action', body);
    _changes.add(AniXForumChange.threads);
  }

  Future<void> approve(int threadId, {int? postId}) => _decide(
    'PATCH',
    threadId,
    postId,
    body: {'publication': AniXPublication.published.name},
  );

  /// [note] is what its author reads in place of the reason.
  Future<void> refuse(
    int threadId,
    AniXRefusal refusal, {
    int? postId,
    String note = '',
  }) => _decide(
    'PATCH',
    threadId,
    postId,
    body: {
      'publication': AniXPublication.refused.name,
      'refusal': refusal.serverName,
      if (note.isNotEmpty) 'note': note,
    },
  );

  /// AniX's answer: publishes a thread that waits ([publishes]), moves it on
  /// to [progress] and, as [isMain], becomes the one on the blue card.
  Future<void> answer(
    int threadId,
    String text, {
    int? parentId,
    AniXProgress? progress,
    bool publishes = false,
    bool isMain = false,
  }) async {
    await _write('POST', 'threads/$threadId/posts', {
      'text': text,
      'parent': ?parentId,
      'progress': ?progress?.name,
      'publish': publishes,
      'main': isMain,
    });
    _changes.add(AniXForumChange.threads);
  }

  Future<void> setProgress(int threadId, AniXProgress progress) =>
      _decide('PATCH', threadId, null, body: {'progress': progress.name});

  /// Whether it still takes replies.
  Future<void> setLocked(int threadId, {required bool isLocked}) =>
      _decide('PATCH', threadId, null, body: {'locked': isLocked});

  /// Takes a private thread out of the queue without an answer.
  Future<void> markHandled(int threadId) =>
      _decide('PATCH', threadId, null, body: const {'done': true});

  Future<void> keepReported(int reportId) async {
    await _write('POST', 'reports/$reportId/keep');
    _changes.add(AniXForumChange.threads);
  }

  /// Deletes it and keeps who wrote it from writing again; the number undoes
  /// that ([unban]).
  Future<int> banAuthor(int threadId, {int? postId}) async {
    final json = await _write('POST', '${_target(threadId, postId)}/ban');
    _changes.add(AniXForumChange.threads);
    return json.integer('person');
  }

  Future<void> unban(int person) async {
    await _write('DELETE', 'bans/$person');
    _changes.add(AniXForumChange.threads);
  }

  Future<bool> termsAccepted() async =>
      _storage.getAniXForumTermsAccepted(await _storage.getUserId() ?? 0);

  Future<void> acceptTerms() async =>
      _storage.saveAniXForumTermsAccepted(await _storage.getUserId() ?? 0);

  void close() {
    unawaited(_updates.close());
    unawaited(_changes.close());
    _service.close();
  }
}
