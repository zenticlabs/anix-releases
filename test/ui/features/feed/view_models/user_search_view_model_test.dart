import 'dart:async';

import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/user_search_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';

class _SearchUserRepository extends UserRepository {
  _SearchUserRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        mediaRepository: FakeMediaRepository(),
      );

  final queries = <String>[];
  final pending = <String, Completer<List<SocialUserSummary>>>{};

  @override
  Future<List<SocialUserSummary>> searchUsers(String query) {
    queries.add(query);
    return (pending[query] = Completer()).future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('debounces typing, strips @ and ignores stale responses', () async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    addTearDown(authVm.dispose);
    final repo = _SearchUserRepository();
    final vm = UserSearchViewModel(
      userRepository: repo,
      authViewModel: authVm,
      debounce: Duration.zero,
    );
    addTearDown(vm.dispose);

    vm
      ..onQueryChanged('@as')
      ..onQueryChanged(' @@ast ');
    await pumpEventQueue();
    expect(repo.queries, ['ast'], reason: 'only the last keystroke searches');
    expect(vm.isLoading, isTrue);

    vm.onQueryChanged('test');
    await pumpEventQueue();
    repo.pending['test']!.complete(const [
      SocialUserSummary(id: 1, name: 'TestUser'),
      SocialUserSummary(id: 2, name: 'Tester'),
    ]);
    repo.pending['ast']!.complete(const [SocialUserSummary(id: 3, name: 'X')]);
    await pumpEventQueue();

    expect(vm.results.map((u) => u.name), ['TestUser', 'Tester']);
    expect(vm.isLoading, isFalse);
    expect(vm.isViewer(vm.results.first), isTrue);
    expect(vm.isViewer(vm.results.last), isFalse);

    vm.onQueryChanged('  ');
    expect(vm.results, isEmpty);
  });
}
