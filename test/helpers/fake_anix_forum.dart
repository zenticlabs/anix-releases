import 'dart:convert';

import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/anix_forum_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fake_auth.dart';
import 'fake_media_repository.dart';
import 'fake_user_repository.dart';

typedef ForumCall = ({
  String method,
  String path,
  String? key,
  Map<String, dynamic> body,
});

/// The server of AniX's forum: answers what [answers] has for "GET home",
/// and `{}` to the rest; a [String] there is one of its errors.
class FakeAniXForumServer {
  final Map<String, Object> answers = {};
  final List<ForumCall> calls = [];

  /// Answers in a later turn of the event loop, as the network does.
  bool isFar = false;

  Iterable<String> get asked =>
      calls.map((call) => '${call.method} ${call.path}');

  late final AniXForumService service = AniXForumService(
    address: 'https://forum.test',
    client: MockClient((request) async {
      final path = request.url.toString().replaceFirst(
        'https://forum.test/v1/',
        '',
      );
      calls.add((
        method: request.method,
        path: path,
        key: request.headers['authorization'],
        body: request.body.isEmpty
            ? const {}
            : jsonDecode(request.body) as Map<String, dynamic>,
      ));
      final answer = answers['${request.method} $path'] ?? const {};
      if (isFar) await Future<void>.delayed(Duration.zero);
      return http.Response.bytes(
        utf8.encode(jsonEncode(answer is String ? {'error': answer} : answer)),
        answer is String ? 400 : 200,
      );
    }),
  );
}

/// The storage of an account that signed in, with the forum's key in memory.
class ForumStorage extends AuthStorageService {
  ForumStorage({this.userId = 7, this.key});

  int? userId;
  String? key;

  /// What lets the phone speak for AniX.
  String? teamKey;

  /// The phone fails to read the key.
  bool isBroken = false;
  int saved = 0;

  @override
  Future<int?> getUserId() async => userId;

  @override
  Future<String> getUsername() async => 'Neko';

  @override
  Future<String?> getForumKey(int userId) async =>
      isBroken ? throw Exception('keystore') : key;

  @override
  Future<String?> getForumTeamKey(int userId) async =>
      isBroken ? throw Exception('keystore') : teamKey;

  @override
  Future<void> saveForumTeamKey(int userId, String? value) async =>
      isBroken ? throw Exception('keystore') : teamKey = value;

  @override
  Future<void> saveForumKey(int userId, String? value) async {
    saved++;
    key = value;
  }
}

class _Profile extends ProfileViewModel {
  _Profile({required super.userRepository, required super.authViewModel});

  @override
  UserProfile get profile => const UserProfile(
    id: 7,
    name: 'Neko',
    avatarUrl: 'https://s4.anilist.co/neko.png',
  );
}

/// Everything AniX's forum needs, over a [FakeAniXForumServer].
class ForumWorld {
  ForumWorld._(this.server, this.storage, this.auth, this.profile);

  static Future<ForumWorld> create({bool signedIn = true}) async {
    final auth = AuthViewModel(
      authRepository: CountingAuthRepository(
        graphqlService: AniListGraphqlService(),
        storageService: AuthStorageService(),
      ),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    if (signedIn) await auth.initialize();
    final profile = _Profile(
      userRepository: RaceFakeUserRepository(RaceFakeMediaRepository()),
      authViewModel: auth,
    );
    addTearDown(profile.dispose);
    final world = ForumWorld._(
      FakeAniXForumServer(),
      ForumStorage(userId: signedIn ? 7 : null, key: signedIn ? 'k' : null),
      auth,
      profile,
    );
    addTearDown(world.repository.close);
    addTearDown(world.viewModel.dispose);
    return world;
  }

  final FakeAniXForumServer server;
  final ForumStorage storage;
  final AuthViewModel auth;
  final ProfileViewModel profile;

  late final AniXForumRepository repository = AniXForumRepository(
    service: server.service,
    storage: storage,
  );
  late final AniXForumViewModel viewModel = AniXForumViewModel(
    repository: repository,
    authViewModel: auth,
    profileViewModel: profile,
  );
}

/// Something that waits for AniX, as its queue tells it.
Map<String, Object?> queueJson(
  String kind,
  int id, {
  Map<String, Object?> more = const {},
}) => {
  ...kind.endsWith('post')
      ? {...postJson(id), 'thread': 50, 'thread_title': 'Thread 50'}
      : threadJson(id),
  'kind': kind,
  'private': kind == 'message',
  'text': 'The text of $kind $id',
  'since': 1700000000,
  if (kind.startsWith('reported')) ...{'report': 90, 'reasons': 'spam,abuse'},
  ...more,
};

Map<String, Object?> announcementJson(int id, {Map<String, Object?>? texts}) =>
    {
      'id': id,
      'created_at': 1700000000,
      'texts':
          texts ??
          {
            'en': {'title': 'News $id', 'text': 'The __text__ of $id'},
          },
    };

Map<String, Object?> threadJson(
  int id, {
  String type = 'suggestion',
  Map<String, Object?> more = const {},
}) => {
  'id': id,
  'type': type,
  'private': false,
  'title': 'Thread $id',
  'name': 'mika',
  'avatar': null,
  'publication': 'published',
  'progress': 'received',
  'locked': false,
  'votes': 3,
  'created_at': 1700000000,
  'changed_at': 1700000000,
  'mine': false,
  'voted': false,
  'replies': 0,
  ...more,
};

Map<String, Object?> postJson(
  int id, {
  int? parent,
  Map<String, Object?> more = const {},
}) => {
  'id': id,
  'parent': parent,
  'name': 'zoe',
  'avatar': null,
  'text': 'Reply $id',
  'publication': 'published',
  'created_at': 1700000000,
  'team': false,
  'mine': false,
  'author': false,
  'likes': 1,
  'liked': false,
  ...more,
};

/// A whole thread, as its own page asks for it.
Map<String, Object?> wholeThreadJson(
  int id, {
  String type = 'suggestion',
  List<Object?> posts = const [],
  bool hasNextPage = false,
  Map<String, Object?> more = const {},
}) => {
  ...threadJson(id, type: type),
  'text': 'The __text__ of $id',
  'answer': null,
  'posts': posts,
  'hasNextPage': hasNextPage,
  ...more,
};
