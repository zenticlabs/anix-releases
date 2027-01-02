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

/// Saves when the test completes [pending], and loads once [loading], when
/// set, completes; records what each save sent.
class _ManualRepository extends AccountOptionsRepository {
  _ManualRepository()
    : super(
        graphqlService: AniListGraphqlService(),
        storage: AuthStorageService(),
      );

  final saves = <AccountOptions>[];
  Completer<void>? pending;
  Completer<void>? loading;
  int loads = 0;
  bool fail = false;

  @override
  Future<AccountOptions> load({bool forceRefresh = false}) async {
    loads++;
    await loading?.future;
    return const AccountOptions();
  }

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

  Future<(AccountOptionsViewModel, _ManualRepository)> signedIn() async {
    final auth = AuthViewModel(authRepository: SignedInAuthRepository());
    await auth.initialize();
    final repo = _ManualRepository();
    final vm = AccountOptionsViewModel(repository: repo, authViewModel: auth);
    return (vm, repo);
  }

  Future<(AccountOptionsViewModel, _ManualRepository)> loaded() async {
    final (vm, repo) = await signedIn();
    await vm.load();
    return (vm, repo);
  }

  test('who asks while the options load waits for that answer', () async {
    final (vm, repo) = await signedIn();
    final loading = repo.loading = Completer<void>();
    unawaited(vm.load());
    AccountOptions? known;
    final asked = vm.load().then((_) => known = vm.options);
    await pumpEventQueue();
    loading.complete();
    await asked;
    expect(known, isNotNull);
    expect(repo.loads, 1);
  });

  test('a save still on its way counts for the reload', () async {
    final (vm, repo) = await loaded();
    unawaited(vm.update((o) => o.copyWith(scoreFormat: 'POINT_100')));
    final needsReload = vm.takeNeedsReload();
    repo.pending!.complete();
    expect(await needsReload, isTrue);

    repo.fail = true;
    final refused = vm.update((o) => o.copyWith(scoreFormat: 'POINT_5'));
    final afterRefusal = vm.takeNeedsReload();
    repo.pending!.complete();
    await expectLater(refused, throwsA(isA<AniListException>()));
    expect(await afterRefusal, isFalse);
  });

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
      expect(await vm.takeNeedsReload(), isTrue);
      expect(await vm.takeNeedsReload(), isFalse);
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
    expect(await vm.takeNeedsReload(), isFalse);
  });
}
