import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/tabs/picture_blend.dart';
import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_picture.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Explore's top: [items] take turns in front of the pile of
/// covers, with their picture behind and their name and score under [title].
/// The next one comes by itself, except while touched, out of sight or with
/// reduced motion; a sideways swipe brings it (or the one before) at once.
class ExploreHero extends StatefulWidget {
  const ExploreHero({
    super.key,
    this.group,
    required this.title,
    required this.items,
    required this.onTapMedia,
  });

  /// How many titles take turns.
  static const int count = 5;

  /// How long each title stays before the next comes by itself.
  static const Duration autoAdvance = Duration(seconds: 6);

  /// Which list [items] are from; another one starts at its first title.
  final Object? group;
  final String title;
  final List<Media> items;
  final ValueChanged<Media> onTapMedia;

  @override
  State<ExploreHero> createState() => _ExploreHeroState();
}

class _ExploreHeroState extends State<ExploreHero>
    with SingleTickerProviderStateMixin {
  late final _blend = AnimationController(
    vsync: this,
    value: 1,
    duration: const Duration(milliseconds: 600),
  );
  int _index = 0;
  int _previous = 0;
  Timer? _timer;
  ValueListenable<TickerModeData>? _tickerMode;
  double _dragged = 0;

  @override
  void initState() {
    super.initState();
    // Hidden by then: it would still be drawn whole on every frame.
    _blend.addStatusListener((status) {
      if (status.isCompleted && _previous != _index) {
        setState(() => _previous = _index);
      }
    });
  }

  int get _count => widget.items.length;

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
  void didUpdateWidget(ExploreHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.group != widget.group) {
      _index = _previous = 0;
      _blend.value = 1;
      _restartTimer();
    }
    if (_index >= _count) _index = 0;
    if (_previous >= _count) _previous = _index;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _tickerMode?.removeListener(_restartTimer);
    _blend.dispose();
    super.dispose();
  }

  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  void _restartTimer() {
    _timer?.cancel();
    if (!mounted ||
        _count < 2 ||
        !(_tickerMode?.value.enabled ?? true) ||
        _isStill) {
      return;
    }
    _timer = Timer(ExploreHero.autoAdvance, () {
      if (!mounted) return;
      // Scrolled past it: the one shown stays for when it comes back.
      final offset = Scrollable.maybeOf(context)?.position.pixels ?? 0;
      if (offset < 120) {
        _show(_index + 1);
      } else {
        _restartTimer();
      }
    });
  }

  void _show(int index) {
    setState(() {
      _previous = _index;
      _index = index % _count;
    });
    if (_isStill) {
      _blend.value = 1;
    } else {
      unawaited(_blend.forward(from: 0));
    }
    _restartTimer();
  }

  void _endDrag(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (_count > 1 && (_dragged.abs() > 40 || speed.abs() > 300)) {
      _show(_index + ((speed == 0 ? _dragged : speed) < 0 ? 1 : -1));
    } else {
      _restartTimer();
    }
  }

  /// The one shown over the one before, which stays whole under it; those
  /// beside it are already there, so that their pictures are ready.
  Widget _pictures() {
    final order = <int>{
      (_index + 1) % _count,
      (_index - 1) % _count,
      _previous,
      _index,
    }.toList()..sort((a, b) => _depth(a) - _depth(b));
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final i in order)
          FadeTransition(
            key: ValueKey(widget.items[i].id),
            opacity: i == _index
                ? _blend
                : i == _previous
                ? kAlwaysCompleteAnimation
                : kAlwaysDismissedAnimation,
            child: TabPicture(media: widget.items[i]),
          ),
      ],
    );
  }

  int _depth(int i) => i == _index
      ? 2
      : i == _previous
      ? 1
      : 0;

  @override
  Widget build(BuildContext context) {
    final media = widget.items[_index];
    final score = media.averageScore;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => widget.onTapMedia(media),
        onHorizontalDragStart: (_) {
          _dragged = 0;
          _timer?.cancel();
        },
        onHorizontalDragUpdate: (details) => _dragged += details.delta.dx,
        onHorizontalDragEnd: _endDrag,
        onHorizontalDragCancel: _restartTimer,
        child: TabHero(
          picture: PictureBlend(
            id: widget.group,
            image: TabPicture.imageOf(media),
            child: _pictures(),
          ),
          leading: _CoverPile(
            key: ValueKey(widget.group),
            items: widget.items,
            front: _index,
          ),
          title: widget.title,
          line: AnimatedSwitcher(
            key: ValueKey(widget.group),
            duration: _isStill
                ? Duration.zero
                : const Duration(milliseconds: 360),
            // The old line is gone before the new one comes.
            switchInCurve: const Interval(0.45, 1),
            switchOutCurve: const Interval(0.55, 1),
            child: Row(
              key: ValueKey(media.id),
              children: [
                Expanded(
                  child: Text(
                    '#${_index + 1} ${media.title.userPreferred}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TabHero.lineStyle,
                  ),
                ),
                // At the edge, so that it never moves with the name's length.
                if (score != null) ...[
                  const SizedBox(width: 10),
                  StarScore(score, fontSize: 13.5),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The covers of [items] from [front] on, three at a time: the one in front
/// leaves to the left and the others move up.
class _CoverPile extends StatelessWidget {
  const _CoverPile({super.key, required this.items, required this.front});

  final List<Media> items;
  final int front;

  static const Size _cover = Size(62, 88);
  static const double _step = 28;
  static const double _ring = 3;
  static const double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final count = items.length;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 450);
    final places = [
      for (var i = 0; i < count; i++) (item: i, at: (i - front) % count),
    ]..sort((a, b) => _depth(a.at, count) - _depth(b.at, count));
    return SizedBox(
      width: _cover.width + _step * (count - 1).clamp(0, 2),
      height: _cover.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (:item, :at) in places)
            AnimatedPositioned(
              key: ValueKey(items[item].id),
              duration: duration,
              curve: Curves.easeOutCubic,
              left:
                  (_hasLeft(at, count) ? -26 : _step * at.clamp(0, 2)) - _ring,
              top: -_ring,
              child: AnimatedOpacity(
                duration: duration,
                curve: Curves.easeOut,
                opacity: at < 3 && !_hasLeft(at, count) ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTheme.amoledBlack,
                    borderRadius: BorderRadius.circular(_radius + _ring),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(_ring),
                    child: MediaCover(
                      imageUrl: items[item].bestCover,
                      width: _cover.width,
                      height: _cover.height,
                      borderRadius: _radius,
                      hero: at == 0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static bool _hasLeft(int at, int count) => count > 3 && at == count - 1;

  static int _depth(int at, int count) => _hasLeft(at, count) ? 1 : -at;
}
