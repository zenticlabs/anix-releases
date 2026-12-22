import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_start_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Row under a short list being watched: Suri holds out one of the user's
/// own planned titles ([suggestions], best first, not empty) on a deck of
/// cards. Throwing the card aside, or a tap on her, shows the next one; after
/// the last, she points to the whole planned list ([onOpenPlanned]), then the
/// deck starts over.
class MyListPlannedPrompt extends StatefulWidget {
  const MyListPlannedPrompt({
    super.key,
    required this.suggestions,
    required this.onStart,
    required this.onOpenDetails,
    required this.onOpenPlanned,
    this.showSwipeHint = false,
    this.onSwipeLearned,
  });

  final List<MediaListEntry> suggestions;
  final ValueChanged<MediaListEntry> onStart;
  final ValueChanged<MediaListEntry> onOpenDetails;
  final VoidCallback onOpenPlanned;

  /// The card once moves aside a little and back, to show that it can be
  /// thrown: the user has not done it yet.
  final bool showSwipeHint;

  /// The hint played, or the user dragged the card: it need not play again.
  final VoidCallback? onSwipeLearned;

  @override
  State<MyListPlannedPrompt> createState() => _MyListPlannedPromptState();
}

class _MyListPlannedPromptState extends State<MyListPlannedPrompt>
    with SingleTickerProviderStateMixin {
  static const _suriSize = 73.0;

  /// Which suggestion shows; one past the last is the whole planned list.
  int _shown = 0;

  /// The card shown was thrown away: the pile already rose into its place.
  bool _thrown = false;

  /// Pile cards deeper than this fade in: they have just joined it.
  int _settledBehind = 2;

  /// How far the card is dragged sideways, in the deck.
  double _dragX = 0;
  bool _pastThrow = false;

  /// Moves the card after a drag, or only the pile after a tap on Suri.
  late final _fly = AnimationController(vsync: this);
  double _flyFrom = 0;
  double _flyTo = 0;
  Curve _flyCurve = Curves.easeOut;
  bool _riseOnly = false;

  /// Where the card is along a nudge, from the animation's value; null
  /// outside one.
  double Function(double t)? _nudgePath;

  Timer? _hintTimer;

  /// Share of the width past which a released card is thrown away.
  static const _throwAt = 0.3;

  int get _count => widget.suggestions.length + 1;
  int get _index => _shown % _count;

  /// The cards still behind this one, two at most.
  int get _behind => (_count - 1 - _index).clamp(0, 2);

  @override
  void initState() {
    super.initState();
    _hintSoon();
  }

  @override
  void didUpdateWidget(MyListPlannedPrompt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showSwipeHint && !oldWidget.showSwipeHint) _hintSoon();
  }

  /// A while after the deck comes into view: the card moves aside a little
  /// and back, the pile peeking out, so that it reads as something to drag.
  void _hintSoon() {
    if (!widget.showSwipeHint || _hintTimer != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _armHint());
  }

  /// The list this card scrolls in, watched until the card is in view.
  ScrollPosition? _watched;

  bool get _onScreen {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || !box.attached) return false;
    final top = box.localToGlobal(Offset.zero).dy;
    // Clear of the bars at the bottom of the screen.
    final bottom = MediaQuery.sizeOf(context).height * 0.9;
    return top >= 0 && top + box.size.height <= bottom;
  }

  void _armHint() {
    if (!mounted || !widget.showSwipeHint || _hintTimer != null) return;
    if (!_onScreen) return _watch();
    _unwatch();
    _hintTimer = Timer(const Duration(milliseconds: 900), () async {
      _hintTimer = null;
      if (!mounted || !widget.showSwipeHint) return;
      if (_fly.isAnimating || _dragX != 0) return;
      if (MediaQuery.disableAnimationsOf(context)) return;
      if (!_onScreen) return _watch();
      widget.onSwipeLearned?.call();
      _nudgePath = (t) =>
          -44 * math.sin(math.pi * Curves.easeInOut.transform(t));
      _fly.duration = const Duration(milliseconds: 700);
      await _fly.forward(from: 0);
      if (!mounted) return;
      _nudgePath = null;
      _fly.value = 0;
      setState(() {});
    });
  }

  void _watch() {
    if (_watched != null) return;
    _watched = Scrollable.maybeOf(context)?.position?..addListener(_armHint);
  }

  void _unwatch() {
    _watched?.removeListener(_armHint);
    _watched = null;
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    _unwatch();
    _fly.dispose();
    super.dispose();
  }

  void _advance({required bool thrown}) {
    final before = _behind;
    setState(() {
      _shown++;
      _thrown = thrown;
      _settledBehind = before - 1;
    });
  }

  Future<void> _next() async {
    if (_fly.isAnimating) return;
    if (_behind > 0) {
      // The pile rises a little before the next card shows.
      _riseOnly = true;
      _flyFrom = _flyTo = 0;
      _fly.duration = AppMotion.of(context, const Duration(milliseconds: 140));
      await _fly.forward(from: 0);
      if (!mounted) return;
      _riseOnly = false;
      _fly.value = 0;
    }
    _advance(thrown: false);
  }

  double get _offset => _nudgePath != null && _fly.isAnimating
      ? _nudgePath!(_fly.value)
      : _fly.isAnimating
      ? _flyFrom + (_flyTo - _flyFrom) * _flyCurve.transform(_fly.value)
      : _dragX;

  void _drag(DragUpdateDetails details, double width) {
    if (_fly.isAnimating) return;
    if (_dragX == 0) {
      _hintTimer?.cancel();
      if (widget.showSwipeHint) widget.onSwipeLearned?.call();
    }
    setState(() => _dragX += details.delta.dx);
    final past = _dragX.abs() > width * _throwAt;
    if (past != _pastThrow) {
      _pastThrow = past;
      if (past) unawaited(HapticFeedback.selectionClick());
    }
  }

  Future<void> _release(DragEndDetails details, double width) async {
    if (_fly.isAnimating) return;
    final velocity = details.primaryVelocity ?? 0;
    final away = _dragX.abs() > width * _throwAt || velocity.abs() > 700;
    final side = _dragX == 0 ? velocity.sign : _dragX.sign;
    _pastThrow = false;
    _flyFrom = _dragX;
    _flyTo = away ? side * width * 1.2 : 0;
    if (away) {
      unawaited(HapticFeedback.lightImpact());
      // As fast as the finger, within reason.
      final speed = math.max(velocity.abs(), 1500.0);
      final ms = ((_flyTo - _flyFrom).abs() / speed * 1000).clamp(120, 260);
      _fly.duration = AppMotion.of(context, Duration(milliseconds: ms.round()));
      _flyCurve = Curves.easeOut;
    } else {
      // Back in place with a little sway.
      _fly.duration = AppMotion.of(context, const Duration(milliseconds: 380));
      _flyCurve = Curves.easeOutBack;
    }
    await _fly.forward(from: 0);
    if (!mounted) return;
    _dragX = 0;
    _fly.value = 0;
    if (away) {
      _advance(thrown: true);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final behind = _behind;
    // Suri goes with the card she holds out.
    final front = TweenAnimationBuilder<double>(
      key: ValueKey(_shown),
      // The first card is simply there.
      tween: Tween(begin: _shown == 0 || _thrown ? 1 : 0.94, end: 1),
      duration: AppMotion.of(context, AppMotion.slide),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) => Transform.scale(
        scale: scale,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [_card(context), _suri(context)],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            onHorizontalDragUpdate: (d) => _drag(d, width),
            onHorizontalDragEnd: (d) => _release(d, width),
            child: AnimatedBuilder(
              animation: _fly,
              child: front,
              builder: (context, front) {
                final offset = _offset;
                // How far the pile has risen toward the front, 0 to 1.
                final rise = _riseOnly
                    ? _fly.value
                    : (offset.abs() / (width * _throwAt)).clamp(0.0, 1.0);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var k = behind; k > 0; k--)
                      _pileCard(k, k - rise, fadeIn: k > _settledBehind),
                    Transform.translate(
                      offset: Offset(offset, 0),
                      // Held at the bottom, like a card between fingers.
                      child: Transform.rotate(
                        angle: offset / width * 0.25,
                        alignment: Alignment.bottomCenter,
                        child: front,
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// The [k]th card of the pile, peeking out below at [depth] (0 = right
  /// under the front card).
  Widget _pileCard(int k, double depth, {required bool fadeIn}) {
    final alpha = depth <= 1 ? 1 - 0.4 * depth : 0.6 - 0.25 * (depth - 1);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated.withValues(alpha: alpha),
        borderRadius: BorderRadius.circular(20 - depth),
      ),
    );
    return Positioned(
      key: ValueKey('pile_$k'),
      left: 8 * depth,
      right: 8 * depth,
      top: 0,
      bottom: -5 * depth,
      // A strip below the front card; grows into a whole one as it comes
      // to the front.
      child: LayoutBuilder(
        builder: (context, box) {
          final full = box.maxHeight - 5 * depth;
          final height = depth >= 1 ? 40.0 : full + (40 - full) * depth;
          return Align(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: fadeIn
                  ? TweenAnimationBuilder<double>(
                      key: ValueKey((_shown, k)),
                      tween: Tween(begin: 0, end: 1),
                      duration: AppMotion.of(context, AppMotion.slide),
                      builder: (context, opacity, child) =>
                          Opacity(opacity: opacity, child: child),
                      child: card,
                    )
                  : card,
            ),
          );
        },
      ),
    );
  }

  /// Stands on the bottom edge of the card, however tall the text is. A tap
  /// on her shows the next suggestion.
  Widget _suri(BuildContext context) => Positioned(
    left: 5,
    bottom: 0,
    child: Semantics(
      button: true,
      label: context.l10n.suggestAnother,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => unawaited(_next()),
        child: const SuriIllustration(
          pose: SuriPose.suggesting,
          size: _suriSize,
        ),
      ),
    ),
  );

  Widget _card(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = widget.suggestions;
    final index = _index;
    final entry = index < suggestions.length ? suggestions[index] : null;
    final (label, title) = entry == null
        ? (l10n.suggestNoneCaught, l10n.suggestSeePlanned)
        : (
            l10n.suggestFromPlanned,
            l10n.suggestTitle(entry.media.title.userPreferred),
          );
    final text = Column(
      key: ValueKey(index),
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
        const SizedBox(height: 3),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            height: 1.25,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
    return SolidBlock(
      radius: 20,
      padding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(_suriSize + 12, 6, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: entry == null
                      ? widget.onOpenPlanned
                      : () => widget.onOpenDetails(entry),
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: AnimatedSwitcher(
                      duration: AppMotion.of(context, AppMotion.pill),
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.centerLeft,
                        children: [...previous, ?current],
                      ),
                      child: text,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (entry == null)
                EntrySubtleActionButton(
                  onTap: widget.onOpenPlanned,
                  radius: 18,
                  minHeight: 36,
                  padding: 14,
                  child: Text(
                    l10n.suggestSee,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                )
              else
                EntryStartButton(onTap: () => widget.onStart(entry)),
            ],
          ),
        ),
      ),
    );
  }
}
