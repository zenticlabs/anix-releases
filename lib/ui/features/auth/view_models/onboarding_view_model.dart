import 'dart:math';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/trending_title.dart';
import 'package:anix/ui/core/utils/cover_top.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:flutter/foundation.dart';

/// What each slide of the onboarding tells about, in order.
enum OnboardingTopic { track, newEpisodes, compare }

/// The trending anime that take turns in the slides of the onboarding, drawn
/// anew every time it opens among those whose cover is calm behind the app's
/// name.
class OnboardingViewModel extends ChangeNotifier with SafeChangeNotifier {
  OnboardingViewModel({
    required this._mediaRepository,
    Random? random,
    this._readCoverTop = CoverTop.read,
  }) : _random = random ?? Random();

  final MediaRepository _mediaRepository;
  final Random _random;
  final Future<CoverTop?> Function(String url) _readCoverTop;

  /// Fewer than this, and a slide would soon repeat itself.
  static const int _minPerTopic = 3;

  Map<OnboardingTopic, List<Media>> _titles = const {};
  Map<int, CoverTop> _tops = const {};
  Map<int, List<String>> _faces = const {};

  /// The title [topic] shows in its turn [round]; null until loaded, or
  /// offline: the slide then has no picture.
  Media? titleFor(OnboardingTopic topic, int round) {
    final titles = _titles[topic] ?? const [];
    return titles.isEmpty ? null : titles[round % titles.length];
  }

  /// How dark the app's name needs [media]'s cover behind it, from 0 to 1.
  double shadeFor(Media? media) => _tops[media?.id]?.shade ?? 0;

  /// Pictures of [media]'s characters, for the two people of the compare card.
  List<String> facesOf(Media media) => _faces[media.id] ?? const [];

  bool _hasPair(Media media) => facesOf(media).length >= 2;

  Future<void> loadTitles() async {
    final trending = await _trending()
      ..shuffle(_random);
    _faces = {for (final title in trending) title.media.id: title.faces};
    final all = await _calmest([for (final title in trending) title.media]);
    if (all.isEmpty) return;

    // Each title goes to one slide only, so none shows up twice in a round.
    final rest = [...all];
    List<Media> take(int count, bool Function(Media media) test) {
      final taken = rest.where(test).take(count).toList();
      rest.removeWhere(taken.contains);
      return taken;
    }

    // Most of what trends is airing: only a third, to leave some for the rest.
    final share = max(_minPerTopic, all.length ~/ 3);
    final episodes = take(share, (m) => (m.airedEpisodes ?? 0) > 0);
    episodes.addAll(take(max(0, _minPerTopic - episodes.length), (_) => true));
    // Its card shows two characters, so only titles with both pictures.
    final compare = take(rest.length ~/ 2, _hasPair);
    if (compare.isEmpty) compare.addAll(all.where(_hasPair));
    _titles = {
      OnboardingTopic.track: rest.isEmpty ? all : rest,
      OnboardingTopic.newEpisodes: episodes.isEmpty ? all : episodes,
      OnboardingTopic.compare: compare.isEmpty ? all : compare,
    };
    notifyListeners();
  }

  /// The [titles] with a calm cover, in the same order; the calmest ones when
  /// they are too few, and all of them if no cover could be read.
  Future<List<Media>> _calmest(List<Media> titles) async {
    final tops = await Future.wait([
      for (final media in titles) _readCoverTop(media.bestCover!),
    ]);
    _tops = {for (final (index, top) in tops.indexed) titles[index].id: ?top};
    if (_tops.isEmpty) return titles;
    final read = titles.where((m) => _tops.containsKey(m.id)).toList();
    final calm = read.where((m) => _tops[m.id]!.isCalm).toList();
    final wanted = _minPerTopic * OnboardingTopic.values.length;
    if (calm.length >= wanted) return calm;
    read.sort((a, b) => _tops[a.id]!.detail.compareTo(_tops[b.id]!.detail));
    return read.take(wanted).toList()..shuffle(_random);
  }

  Future<List<TrendingTitle>> _trending() async {
    try {
      final titles = await _mediaRepository.trendingTitles(perPage: 36);
      return [
        for (final title in titles)
          if (title.media.isReleased &&
              (title.media.bestCover ?? '').isNotEmpty)
            title,
      ];
    } catch (_) {
      return [];
    }
  }
}
