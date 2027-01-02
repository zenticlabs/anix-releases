import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('remembers the layout, nothing before a choice', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ListPreferencesRepository(storage: AuthStorageService());
    expect(await repo.loadViewMode(), isNull);

    await repo.saveViewMode(ListViewMode.grid);
    final next = ListPreferencesRepository(storage: AuthStorageService());
    expect(await next.loadViewMode(), ListViewMode.grid);
  });

  test('ignores values from another version', () async {
    SharedPreferences.setMockInitialValues({'anix_list_view_mode': 'gone'});
    final repo = ListPreferencesRepository(storage: AuthStorageService());
    expect(await repo.loadViewMode(), isNull);
  });

  test('the names of older versions still count', () async {
    SharedPreferences.setMockInitialValues({
      'anix_list_view_mode': 'gridCompact',
    });
    final repo = ListPreferencesRepository(storage: AuthStorageService());
    expect(await repo.loadViewMode(), ListViewMode.grid);
    await AuthStorageService().saveListViewMode('listCompact');
    expect(await repo.loadViewMode(), ListViewMode.compact);
  });

  test('keeps each list default order, All included', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ListPreferencesRepository(storage: AuthStorageService());
    await repo.saveDefaultSorts({
      null: ListSortOption.title,
      MediaListStatus.paused: ListSortOption.updated,
    });
    expect(await repo.loadDefaultSorts(), {
      null: ListSortOption.title,
      MediaListStatus.paused: ListSortOption.updated,
    });
  });

  test('remembers the finished titles left in Watching', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ListPreferencesRepository(storage: AuthStorageService());
    expect(await repo.loadKeptWatching(), isEmpty);
    await repo.saveKeptWatching({3, 8});
    expect(await repo.loadKeptWatching(), {3, 8});
  });
}
