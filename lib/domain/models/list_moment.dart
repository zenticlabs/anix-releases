import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';

/// Something about the viewer's list worth saying when it opens, one at a
/// time: most days there is nothing.
sealed class ListMoment {
  const ListMoment();

  /// What makes it the same message while its numbers change.
  Object get id;

  /// Nothing more to say: it leaves by itself.
  bool get isOver => false;
}

/// A round number of episodes or chapters is near, or was just reached.
class RoundNumberMoment extends ListMoment {
  const RoundNumberMoment({
    required this.goal,
    required this.left,
    required this.type,
  });

  final int goal;
  final int left;
  final MediaType type;

  bool get isReached => left == 0;

  @override
  Object get id => (RoundNumberMoment, type, goal);
}

/// A title with one or two episodes left; over once it is finished.
class NearlyDoneMoment extends ListMoment {
  const NearlyDoneMoment(this.entry, {required this.left});

  final MediaListEntry entry;
  final int left;

  @override
  bool get isOver => left == 0;

  @override
  Object get id => (NearlyDoneMoment, entry.mediaId);
}

/// A title being watched that was left alone for long; over once it goes on.
class StoppedMoment extends ListMoment {
  const StoppedMoment(this.entry, {this.isBack = false});

  /// The title as it was found.
  final MediaListEntry entry;
  final bool isBack;

  @override
  bool get isOver => isBack;

  @override
  Object get id => (StoppedMoment, entry.mediaId);
}

/// What was finished in the month before this one.
class LastMonthMoment extends ListMoment {
  const LastMonthMoment({
    required this.month,
    required this.titles,
    required this.hours,
    required this.best,
  });

  /// The first day of that month.
  final DateTime month;
  final int titles;
  final int hours;
  final Media best;

  @override
  Object get id => (LastMonthMoment, month);
}

/// A loved title was finished some years ago, these days.
class AnniversaryMoment extends ListMoment {
  const AnniversaryMoment(this.entry, {required this.years});

  final MediaListEntry entry;
  final int years;

  @override
  Object get id => (AnniversaryMoment, entry.mediaId, years);
}

/// A single title is left to watch, with others planned.
class LastTitleMoment extends ListMoment {
  const LastTitleMoment({required this.planned, required this.next});

  final int planned;

  /// The planned title to start with.
  final Media next;

  @override
  Object get id => LastTitleMoment;
}
