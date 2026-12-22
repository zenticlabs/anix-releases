import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The top [DiscoverSpotlight.count] of [items] written on Explore's top
/// picture, one at a time: a swipe brings the next one, with page dots below.
/// Every [autoAdvance] it moves on by itself, except while touched, out of
/// sight (another tab or screen, scrolled away) or with reduced motion.
class DiscoverSpotlight extends StatefulWidget {
  const DiscoverSpotlight({
    super.key,
    required this.items,
    required this.labelFor,
    required this.onTapMedia,
    required this.page,
  });

  static const int count = 5;

  /// How long each title stays before the next comes by itself.
  static const Duration autoAdvance = Duration(seconds: 6);

  /// How long the move to the next title takes.
  static const Duration advanceDuration = Duration(milliseconds: 600);

  final List<Media> items;

  /// The line above the title of the one at this rank, from 1.
  final String Function(int rank) labelFor;
  final ValueChanged<Media> onTapMedia;

  /// Follows the one shown, for the picture behind it.
  final ValueNotifier<int> page;

  @override
  State<DiscoverSpotlight> createState() => _DiscoverSpotlightState();
}

class _DiscoverSpotlightState extends State<DiscoverSpotlight> {
  late final _pages = PageController(initialPage: widget.page.value);
  Timer? _timer;
  ValueListenable<TickerModeData>? _tickerMode;
  bool _touching = false;

  int get _shownCount => math.min(widget.items.length, DiscoverSpotlight.count);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (tickerMode != _tickerMode) {
      _tickerMode?.removeListener(_restartTimer);
      _tickerMode = tickerMode..addListener(_restartTimer);
    }
    _restartTimer();
  }

  @override
  void didUpdateWidget(DiscoverSpotlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) _restartTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tickerMode?.removeListener(_restartTimer);
    _pages.dispose();
    super.dispose();
  }

  /// Counts [DiscoverSpotlight.autoAdvance] again from now, when the
  /// spotlight may move by itself.
  void _restartTimer() {
    _timer?.cancel();
    _timer = null;
    if (!mounted ||
        _touching ||
        _shownCount < 2 ||
        !(_tickerMode?.value.enabled ?? true) ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _timer = Timer(DiscoverSpotlight.autoAdvance, _advance);
  }

  void _advance() {
    if (!mounted || !_pages.hasClients) return;
    // Scrolled past it: keep the title shown for when it comes back.
    final scroll = Scrollable.maybeOf(context)?.position;
    final height = context.size?.height ?? 0;
    if (scroll == null || scroll.pixels < height) {
      final next = (widget.page.value + 1) % _shownCount;
      unawaited(
        _pages.animateToPage(
          next,
          duration: DiscoverSpotlight.advanceDuration,
          curve: Curves.easeInOutCubic,
        ),
      );
    }
    _restartTimer();
  }

  /// A finger on the spotlight holds it; letting go counts from zero.
  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _touching = true;
      _restartTimer();
    } else if (notification is ScrollEndNotification && _touching) {
      _touching = false;
      _restartTimer();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.items.take(DiscoverSpotlight.count).toList();
    final scheme = Theme.of(context).colorScheme;
    // A label, three lines of title and two of facts.
    final height = math.max(
      HighlightLockup.height,
      MediaQuery.textScalerOf(context).scale(168) + HighlightLockup.bottomGap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: PageView.builder(
              controller: _pages,
              onPageChanged: (page) => widget.page.value = page,
              itemCount: shown.length,
              itemBuilder: (context, index) => Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _Highlight(
                    media: shown[index],
                    label: widget.labelFor(index + 1),
                    onTap: () => widget.onTapMedia(shown[index]),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (shown.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ValueListenableBuilder<int>(
              valueListenable: widget.page,
              builder: (context, page, _) => Row(
                children: [
                  for (var i = 0; i < shown.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.only(right: 6),
                      width: i == page ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == page
                            ? scheme.primary
                            : AppTheme.borderSubtle,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.media,
    required this.label,
    required this.onTap,
  });

  final Media media;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final score = media.averageScore;
    return HighlightLockup(
      onTap: onTap,
      label: label,
      title: media.title.userPreferred,
      cover: Padding(
        padding: const EdgeInsets.only(bottom: HighlightLockup.bottomGap),
        child: MediaCover(
          imageUrl: media.bestCover,
          coverColorHex: media.coverColorHex,
          width: HighlightLockup.coverSize.width,
          height: HighlightLockup.coverSize.height,
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (media.genres.isNotEmpty) HighlightGenres(media.genres),
            const SizedBox(height: 3),
            Row(
              children: [
                Flexible(
                  child: Text(
                    [
                      media.posterLine(context.l10n, withYear: true),
                      if (score != null) '',
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HighlightGenres.textStyle,
                  ),
                ),
                if (score != null)
                  AppScoreBadge(
                    score100: score.toDouble(),
                    displayText: AppScoreBadge.communityText(score),
                    fontSize: 12,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
