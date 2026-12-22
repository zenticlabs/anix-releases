import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/fake_auth.dart';
import '../../../../../helpers/fake_media_repository.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<MyListViewModel> load(List<MediaListEntry> entries) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.signInWithToken(token: 'tok');
    final repo = FakeMediaRepository();
    repo.pendingLists[MediaType.anime] = Completer()..complete(entries);
    final vm = MyListViewModel(mediaRepository: repo, authViewModel: authVm);
    await vm.loadLists();
    vm.setViewMode(ListViewMode.list);
    return vm;
  }

  List<List<Object?>> sections(MyListViewModel vm) => [
    for (final s in myListSections(l10n, vm, vm.filteredEntries))
      [s.title, for (final e in s.entries) e.id],
  ];

  test('sets apart what is still to come, below the highlight', () async {
    final vm = await load([
      sampleEntry(id: 1),
      sampleEntry(id: 2),
      sampleEntry(id: 3, progress: 0, mediaStatus: 'NOT_YET_RELEASED'),
      for (final id in [4, 5])
        sampleEntry(id: id, status: MediaListStatus.planning, progress: 0),
      sampleEntry(
        id: 6,
        status: MediaListStatus.planning,
        progress: 0,
        mediaStatus: 'NOT_YET_RELEASED',
      ),
    ]);
    vm.setSelectedStatus(MediaListStatus.current);
    final other = vm.highlight!.id == 1 ? 2 : 1;
    expect(sections(vm), [
      [null, other],
      ['Caught up', 3],
    ]);

    vm.setSelectedStatus(MediaListStatus.planning);
    final planned = vm.highlight!.id == 4 ? 5 : 4;
    expect(sections(vm), [
      [null, planned],
      ['Not released yet', 6],
    ]);
  });

  test('a search or another order shows one plain list', () async {
    final vm = await load([
      sampleEntry(id: 1),
      sampleEntry(id: 2, progress: 0, mediaStatus: 'NOT_YET_RELEASED'),
    ]);
    vm.setSelectedStatus(MediaListStatus.current);
    vm.setFilterQuery('frieren');
    expect(sections(vm), [
      [null, 1, 2],
    ]);
  });

  test('with nothing to continue, suggestions take the highlight', () async {
    final vm = await load([
      for (final id in [1, 2])
        sampleEntry(id: id, progress: 0, mediaStatus: 'NOT_YET_RELEASED'),
      for (final id in [4, 5, 6])
        sampleEntry(id: id, status: MediaListStatus.planning, progress: 0),
    ]);
    vm.setSelectedStatus(MediaListStatus.current);
    expect(vm.highlight, isNull);
    // The planned list's own highlight is left out.
    expect(vm.highlightSuggestions, hasLength(2));
    expect(vm.startablePlannedCount, 3);
    // Both caught-up titles stay in their section.
    expect(sections(vm), [
      ['Caught up', 1, 2],
    ]);
  });
}
