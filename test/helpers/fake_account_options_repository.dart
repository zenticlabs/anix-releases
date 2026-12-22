import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/account_options.dart';

/// Keeps the account options in memory; counts the saves.
class MemoryAccountOptionsRepository extends AccountOptionsRepository {
  MemoryAccountOptionsRepository([this.stored = const AccountOptions()])
    : super(
        graphqlService: AniListGraphqlService(),
        storage: AuthStorageService(),
      );

  AccountOptions stored;
  int saves = 0;

  @override
  Future<AccountOptions> load({bool forceRefresh = false}) async => stored;

  @override
  Future<AccountOptions> update(
    AccountOptions current,
    AccountOptions next,
  ) async {
    saves++;
    return stored = next;
  }
}
