import 'dart:async';

import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';

/// Saves when the test completes [pending]; records what each save sent.
class _ManualRepository extends AccountOptionsRepository {
  _ManualRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        storage: AuthStorageService(),
      );

  final saves = <AccountOptions>[];
  Completer<void>? pending;
  bool fail = false;

  @override
  Future<AccountOptions> load({bool forceRefresh = false}) async =>
      const AccountOptions();

  @override
  Future<AccountOptions> update(
    AccountOptions current,
    AccountOptions next,
  ) async {
    saves.add(next);
    pending = Completer<void>();
    await pending!.future;
    if (fail) throw const AniListException(AniListErrorCode.offline);
    return next;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(AccountOptionsViewModel, _ManualRepository)> loaded() async {
    final auth = AuthViewModel(authRepository: SignedInAuthRepository());
    await auth.initialize();
    final repo = _ManualRepository();
    final vm = AccountOptionsViewModel(repository: repo, authViewModel: auth);
    await vm.load();
    return (vm, repo);
  }

  test(
    'shows a change at once; changes made meanwhile go in one save',
    () async {
      final (vm, repo) = await loaded();
      final first = vm.update((o) => o.copyWith(scoreFormat: 'POINT_100'));
      expect(vm.options!.scoreFormat, 'POINT_100');
      unawaited(vm.update((o) => o.copyWith(titleLanguage: 'NATIVE')));
      unawaited(vm.update((o) => o.copyWith(titleLanguage: 'ENGLISH')));
      repo.pending!.complete();
      await pumpEventQueue();
      expect(repo.saves, hasLength(2));
      expect(repo.saves.last.titleLanguage, 'ENGLISH');
      repo.pending!.complete();
      await first;
      expect(vm.options!.titleLanguage, 'ENGLISH');
      expect(vm.takeNeedsReload(), isTrue);
      expect(vm.takeNeedsReload(), isFalse);
    },
  );

  test('a failed save goes back to what AniList has', () async {
    final (vm, repo) = await loaded();
    repo.fail = true;
    final saving = vm.update((o) => o.copyWith(displayAdultContent: true));
    expect(vm.options!.displayAdultContent, isTrue);
    repo.pending!.complete();
    await expectLater(saving, throwsA(isA<AniListException>()));
    expect(vm.options!.displayAdultContent, isFalse);
    expect(vm.takeNeedsReload(), isFalse);
  });
}
