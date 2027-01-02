import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/my_list_samples.dart';
import '../../../../helpers/sample_entries.dart';

final _now = DateTime(2026, 1, 20);

int _daysAgo(int days) =>
    _now.subtract(Duration(days: days)).millisecondsSinceEpoch ~/ 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<ListMomentViewModel> momentsOver(
    List<MediaListEntry> entries, {
    ListPreferencesRepository? preferences,
  }) async {
    final (:vm, repo: _) = await myListOf(entries);
    final moments = ListMomentViewModel(
      vm,
      preferences: preferences,
      now: () => _now,
    );
    addTearDown(moments.dispose);
    await pumpEventQueue();
    return moments;
  }

  test('a stopped title that was read is not there next time', () async {
    final preferences = ListPreferencesRepository(
      storage: AuthStorageService(),
    );
    final entries = [
      sampleEntry(id: 1).copyWith(updatedAt: _daysAgo(1)),
      sampleEntry(id: 2).copyWith(updatedAt: _daysAgo(80)),
    ];
    final moments = await momentsOver(entries, preferences: preferences);
    final moment = moments.current!;
    expect(moment, isA<StoppedMoment>());
    // It comes up once, not each time its tab is picked.
    expect(moments.enters(moment), isTrue);
    expect(moments.enters(moment), isFalse);
    // Not read yet, it would come again.
    moments.reopen();
    expect(moments.current, isA<StoppedMoment>());
    moments
      ..markRead(moment)
      ..markRead(moment);
    // Still there until the list opens again.
    expect(moments.current, isA<StoppedMoment>());
    moments.reopen();
    expect(moments.current, isNull);
    await pumpEventQueue();
    final saved = await preferences.loadListMoments();
    expect(saved, contains('ignored:1'));

    final next = await momentsOver(entries, preferences: preferences);
    expect(next.current, isNull);
    next.markFollowed(moment);
    await pumpEventQueue();
    expect(
      await preferences.loadListMoments(),
      isNot(contains(startsWith('ignored'))),
    );
  });

  test('a nearly done title that was read is not there next time', () async {
    final moments = await momentsOver([
      sampleEntry(id: 1).copyWith(updatedAt: _daysAgo(1)),
      sampleEntry(id: 2, progress: 12).copyWith(updatedAt: _daysAgo(2)),
    ]);
    final moment = moments.current!;
    expect(moment, isA<NearlyDoneMoment>());
    moments.markRead(moment);
    // Still there until the list opens again.
    expect(moments.current, isA<NearlyDoneMoment>());
    moments.reopen();
    expect(moments.current, isNull);
  });

  test('the round number is followed live and stays when reached', () async {
    final entry = sampleEntry(progress: 98, episodes: 300);
    final (:vm, repo: _) = await myListOf([entry]);
    final moments = ListMomentViewModel(vm, now: () => _now);
    addTearDown(moments.dispose);
    await pumpEventQueue();
    RoundNumberMoment now() => moments.current! as RoundNumberMoment;
    expect(now().left, 2);
    await vm.incrementProgress(vm.allEntries.single);
    expect(now().left, 1);
    await vm.incrementProgress(vm.allEntries.single);
    expect(now().isReached, isTrue);
    moments.reopen();
    expect(moments.current, isNull);
  });

  test('once left, it does not come back by itself', () async {
    final moments = await momentsOver([
      sampleEntry(id: 1).copyWith(updatedAt: 9),
      sampleEntry(id: 2, progress: 12),
    ]);
    final moment = moments.current!;
    expect(moment, isA<NearlyDoneMoment>());
    moments.leave(moment);
    expect(moments.current, isNull);
  });
}
