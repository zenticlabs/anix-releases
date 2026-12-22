import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';

/// A title on both lists, out of 10; 0 is not scored.
DuoSharedItem duoItem(
  int id,
  double mine,
  double friend, {
  String? title,
  bool isAdult = false,
  bool isPrivate = false,
}) {
  final media = Media(
    id: id,
    type: MediaType.anime,
    title: MediaTitle(userPreferred: title ?? 'Show $id'),
    isAdult: isAdult,
  );
  MediaListEntry entry(double score, {bool isPrivate = false}) =>
      MediaListEntry(
        id: id,
        mediaId: id,
        status: MediaListStatus.completed,
        score: score,
        progress: 12,
        isPrivate: isPrivate,
        media: media,
      );
  return DuoSharedItem(
    media: media,
    myEntry: entry(mine, isPrivate: isPrivate),
    friendEntry: entry(friend),
  );
}

DuoComparison duoComparison(
  List<DuoSharedItem> shared, {
  int percent = 87,
  String me = 'bia',
  String friend = 'rafa',
}) => DuoComparison(
  me: UserProfile(id: 1, name: me),
  friend: UserProfile(id: 2, name: friend),
  shared: shared,
  onlyMe: const [],
  onlyFriend: const [],
  compatibilityPercent: percent,
);
