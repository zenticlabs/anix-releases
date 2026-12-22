import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile.dart';

/// Consecutive list activities of one user as a collapsible "card deck", so
/// marathon sessions don't flood the Feed: updates of the same title
/// ([groupConsecutive]), or of several titles in a row ([groupForFeed]).
/// A deck holds one kind of activity: planning and watching stay apart.
class FeedActivityDeckGroup {
  FeedActivityDeckGroup({required List<FeedActivityItem> items})
    : assert(items.isNotEmpty),
      items = List.unmodifiable(items);

  final List<FeedActivityItem> items;

  FeedActivityItem get latest => items.first;
  FeedActivityItem get oldest => items.last;
  bool get isDeck => items.length > 1;
  int get count => items.length;
  String get groupKey => 'deck_${latest.id}';
  Media? get media => latest.media;
  SocialUserSummary get user => latest.user;

  /// One group per title, the most recently updated first. Just this one when
  /// every activity is about the same title.
  late final List<FeedActivityDeckGroup> titles = _groupByTitle();

  bool get isMultiTitle => titles.length > 1;

  List<FeedActivityDeckGroup> _groupByTitle() {
    final byMedia = <int?, List<FeedActivityItem>>{};
    for (final item in items) {
      (byMedia[item.media?.id] ??= []).add(item);
    }
    if (byMedia.length <= 1) return [this];
    return [
      for (final titleItems in byMedia.values)
        FeedActivityDeckGroup(items: titleItems),
    ];
  }

  int get totalLikes => items.fold(0, (sum, i) => sum + i.likeCount);
  int get totalReplies => items.fold(0, (sum, i) => sum + i.replyCount);
  bool get anyLiked => items.any((i) => i.isLiked);

  /// The deck's combined action: one episode/chapter range for marathons.
  ListActivityAction? get action {
    final single = latest.action;
    if (!isDeck || single == null) return single;
    final kind = single.kind;
    if (kind != ListActivityKind.watched && kind != ListActivityKind.read) {
      return single;
    }
    final numbers = _extractProgressNumbers(
      isWatch: kind == ListActivityKind.watched,
    );
    if (numbers.isEmpty) return (kind: kind, range: null);
    var minVal = numbers.first;
    var maxVal = numbers.first;
    for (final n in numbers.skip(1)) {
      if (n < minVal) minVal = n;
      if (n > maxVal) maxVal = n;
    }
    return (
      kind: kind,
      range: minVal == maxVal ? '$maxVal' : '$minVal – $maxVal',
    );
  }

  List<int> _extractProgressNumbers({required bool isWatch}) {
    final numbers = <int>[];
    final digitsRe = RegExp(r'\d+');
    for (final item in items) {
      final lower = item.statusText.toLowerCase();
      final matchesAction = isWatch
          ? (lower.contains('watched episode') || lower.contains('assistiu'))
          : (lower.contains('read chapter') || lower.contains('leu'));
      if (!matchesAction) continue;
      final prog = item.progressText;
      if (prog == null || prog.trim().isEmpty) continue;
      for (final m in digitsRe.allMatches(prog)) {
        final parsed = int.tryParse(m.group(0)!);
        if (parsed != null) numbers.add(parsed);
      }
    }
    return numbers;
  }

  static bool _canGroup(FeedActivityItem prev, FeedActivityItem curr) {
    if (prev.kind != FeedActivityKind.list ||
        curr.kind != FeedActivityKind.list) {
      return false;
    }
    final prevMedia = prev.media;
    final currMedia = curr.media;
    if (prevMedia == null || currMedia == null || prevMedia.id <= 0) {
      return false;
    }
    return prevMedia.id == currMedia.id &&
        _sameUser(prev, curr) &&
        _sameKind(prev, curr);
  }

  static bool _sameKind(FeedActivityItem prev, FeedActivityItem curr) {
    final kind = prev.action?.kind;
    return kind == curr.action?.kind &&
        (kind != ListActivityKind.other || prev.statusText == curr.statusText);
  }

  static bool _sameUser(FeedActivityItem prev, FeedActivityItem curr) {
    if (prev.user.id > 0 && curr.user.id > 0) {
      return prev.user.id == curr.user.id;
    }
    return prev.user.name.trim().toLowerCase() ==
        curr.user.name.trim().toLowerCase();
  }

  static List<FeedActivityDeckGroup> groupConsecutive(
    List<FeedActivityItem> activities,
  ) {
    if (activities.isEmpty) return const [];
    final result = <FeedActivityDeckGroup>[];
    var run = <FeedActivityItem>[activities.first];
    for (var i = 1; i < activities.length; i++) {
      final item = activities[i];
      if (_canGroup(run.last, item)) {
        run.add(item);
      } else {
        result.add(FeedActivityDeckGroup(items: run));
        run = <FeedActivityItem>[item];
      }
    }
    result.add(FeedActivityDeckGroup(items: run));
    return result;
  }

  /// Fewer titles than this in a row stay as separate cards.
  static const int minTitlesPerDeck = 3;
  static const int _maxSpanSeconds = 24 * 60 * 60;

  /// [groupConsecutive], then joins what one user did with [minTitlesPerDeck]
  /// or more titles in a row, all within a day.
  static List<FeedActivityDeckGroup> groupForFeed(
    List<FeedActivityItem> activities,
  ) {
    final result = <FeedActivityDeckGroup>[];
    var run = <FeedActivityDeckGroup>[];

    void closeRun() {
      if (run.isEmpty) return;
      final joined = FeedActivityDeckGroup(
        items: [for (final group in run) ...group.items],
      );
      if (joined.titles.length >= minTitlesPerDeck) {
        result.add(joined);
      } else {
        result.addAll(run);
      }
      run = [];
    }

    for (final group in groupConsecutive(activities)) {
      final joins =
          run.isNotEmpty &&
          run.last.media != null &&
          group.media != null &&
          _sameUser(run.last.latest, group.latest) &&
          _sameKind(run.last.latest, group.latest) &&
          run.first.latest.createdAt - group.oldest.createdAt <=
              _maxSpanSeconds;
      if (!joins) closeRun();
      run.add(group);
    }
    closeRun();
    return result;
  }
}
