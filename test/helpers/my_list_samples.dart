import 'dart:async';

import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_auth.dart';
import 'fake_media_repository.dart';
import 'pump.dart';
import 'sample_entries.dart';

/// A signed-in My List with three anime: two watched (one with Horror),
/// one rewatched in the user's own list "Classics". Run it in `runAsync`.
Future<MyListViewModel> myListWithThreeEntries({
  Map<int, Set<String>>? tags = const {},
}) async {
  final authVm = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  await authVm.signInWithToken(token: 'tok');
  final repo = FakeMediaRepository()
    ..listTags = tags
    ..userListBuilder = (_, type) => type == MediaType.anime
        ? [
            sampleEntry(id: 1, genres: const ['Action', 'Horror']),
            sampleEntry(id: 2, genres: const ['Drama']),
            sampleEntry(
              id: 3,
              status: MediaListStatus.repeating,
              genres: const ['Comedy'],
            ).copyWith(customLists: const ['Classics']),
          ]
        : const [];
  final vm = MyListViewModel(mediaRepository: repo, authViewModel: authVm);
  await vm.loadLists();
  return vm;
}

Widget openerForTest(void Function(BuildContext) open) => wrapCardForTest(
  textScale: 1.6,
  child: Builder(
    builder: (context) =>
        TextButton(onPressed: () => open(context), child: const Text('open')),
  ),
);

/// A signed-in My List that has loaded [entries], and the repository behind.
Future<({MyListViewModel vm, FakeMediaRepository repo})> myListOf(
  List<MediaListEntry> entries, {
  ListPreferencesRepository? preferences,
}) async {
  final authVm = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  await authVm.signInWithToken(token: 'tok');
  final repo = FakeMediaRepository()
    ..savedMedia = {for (final entry in entries) entry.mediaId: entry.media}
    ..userListBuilder = (_, type) => [
      for (final entry in entries)
        if (entry.media.type == type) entry,
    ];
  final vm = MyListViewModel(
    mediaRepository: repo,
    authViewModel: authVm,
    preferences: preferences,
  );
  await vm.loadLists(both: true);
  await pumpEventQueue();
  return (vm: vm, repo: repo);
}

/// A list kept from an earlier launch, with only [old], while AniList's own is
/// on its way: `fresh` is what it turns out to have.
Future<
  ({
    MyListViewModel vm,
    OneTitleRepository repo,
    Completer<List<MediaListEntry>> fresh,
  })
>
savedListOf(MediaListEntry old) async {
  final auth = AuthViewModel(
    authRepository: FakeAuthRepository(),
    enableDeepLinks: false,
  );
  await auth.signInWithToken(token: 'tok');
  final fresh = Completer<List<MediaListEntry>>();
  final repo = OneTitleRepository(old)
    ..savedMedia = {old.mediaId: old.media}
    ..pendingLists[old.media.type] = fresh;
  final vm = MyListViewModel(mediaRepository: repo, authViewModel: auth);
  unawaited(vm.loadLists(both: true));
  await pumpEventQueue();
  return (vm: vm, repo: repo, fresh: fresh);
}

/// Keeps what it is told to save, as AniList does.
class OneTitleRepository extends FakeMediaRepository {
  OneTitleRepository(this.old);

  /// The title as an earlier launch left it here, and as AniList has it.
  final MediaListEntry old;
  late MediaListEntry onSite = old;

  static const today = FuzzyDate(year: 2027, month: 1, day: 1);

  @override
  Future<List<MediaListEntry>?> savedUserList({
    required String userName,
    required MediaType type,
  }) async => type == old.media.type ? [old] : null;

  @override
  Future<MediaListEntry> saveEntry({
    int? entryId,
    required int mediaId,
    required MediaListStatus status,
    required int progress,
    int? progressVolumes,
    double? score,
    int? repeat,
    String? notes,
    bool? isPrivate,
    List<double>? advancedScores,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
  }) async {
    await super.saveEntry(mediaId: mediaId, status: status, progress: progress);
    final finishes =
        status == MediaListStatus.completed && onSite.status != status;
    return onSite = onSite.copyWith(
      status: status,
      progress: progress,
      progressVolumes: progressVolumes,
      score: score,
      repeat:
          repeat ??
          (finishes && onSite.status == MediaListStatus.repeating
              ? onSite.repeat + 1
              : null),
      notes: notes,
      isPrivate: isPrivate,
      startedAt: startedAt,
      completedAt: completedAt ?? (finishes ? today : null),
    );
  }
}
