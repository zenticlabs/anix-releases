import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_auth.dart';

void main() {
  late SearchHistoryRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = SearchHistoryRepository(storage: AuthStorageService());
  });

  test('keeps the newest search first without case duplicates', () async {
    await repo.add('Frieren');
    await repo.add('one piece');
    final list = await repo.add('  frieren ');
    expect(list, ['frieren', 'one piece']);
    expect(await repo.load(), ['frieren', 'one piece']);
  });

  test('ignores blank searches and keeps at most maxEntries', () async {
    expect(await repo.add('   '), isEmpty);
    for (var i = 0; i < SearchHistoryRepository.maxEntries + 3; i++) {
      await repo.add('q$i');
    }
    final list = await repo.load();
    expect(list.length, SearchHistoryRepository.maxEntries);
    expect(list.first, 'q${SearchHistoryRepository.maxEntries + 2}');
  });

  test('removes one search or clears all', () async {
    await repo.add('a');
    await repo.add('b');
    expect(await repo.remove('A'), ['b']);
    await repo.clear();
    expect(await repo.load(), isEmpty);
  });

  test('signing out clears the history', () async {
    final storage = AuthStorageService(secureStorage: MemorySecureStorage());
    await SearchHistoryRepository(storage: storage).add('frieren');
    await storage.clearAllSession();
    expect(await storage.getRecentSearches(), isEmpty);
  });
}
