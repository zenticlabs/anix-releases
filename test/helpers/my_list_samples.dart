import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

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
