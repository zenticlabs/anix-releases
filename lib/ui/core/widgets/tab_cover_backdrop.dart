import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Art behind the top of a main tab: a [picture] as tall as [height], or down
/// to `anchorOverlap` past [fadeEndAnchor]. Purely decorative; [child] draws
/// on top. The art fades into the black page over the first [fadeDistance] of
/// vertical scroll in [child], so the header settles on plain black while
/// reading, and mostly while [dimmed].
class TabCoverBackdrop extends StatefulWidget {
  const TabCoverBackdrop({
    super.key,
    this.fadeEndAnchor,
    this.anchorOverlap = 56,
    required this.picture,
    this.dimmed = false,
    required this.child,
  });

  /// Where the content starts in [child], measured after layout: the art ends
  /// [anchorOverlap] past its top.
  final GlobalKey? fadeEndAnchor;

  final double anchorOverlap;

  /// Fades to the page color at its own bottom, such as a `TopPicture`.
  final Widget picture;

  /// Fades most of the art out (e.g. while the user types a search).
  final bool dimmed;

  final Widget child;

  static const double height = 440;

  /// Scroll distance over which the art fades out.
  static const double fadeDistance = 140;

  @override
  State<TabCoverBackdrop> createState() => _TabCoverBackdropState();
}

class _TabCoverBackdropState extends State<TabCoverBackdrop> {
  /// How far [TabCoverBackdrop.child] is scrolled, up to the fade's end.
  final _offset = ValueNotifier<double>(0);
  double? _anchorTop;

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  /// Measures [TabCoverBackdrop.fadeEndAnchor] after this frame's layout.
  void _scheduleAnchorMeasure() {
    if (widget.fadeEndAnchor == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor = widget.fadeEndAnchor?.currentContext?.findRenderObject();
      final self = context.findRenderObject();
      if (anchor is! RenderBox || self is! RenderBox || !anchor.attached) {
        return;
      }
      final top = anchor.localToGlobal(Offset.zero, ancestor: self).dy;
      if (_anchorTop == null || (top - _anchorTop!).abs() > 0.5) {
        setState(() => _anchorTop = top);
      }
    });
  }

  double get _artHeight {
    final top = widget.fadeEndAnchor == null ? null : _anchorTop;
    return top == null ? TabCoverBackdrop.height : top + widget.anchorOverlap;
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0) _follow(notification.metrics);
    return false;
  }

  /// Also covers a list swapped for a shorter or fresh one, which moves the
  /// content without any scrolling.
  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _follow(notification.metrics);
    return false;
  }

  void _follow(ScrollMetrics metrics) {
    if (metrics.axis != Axis.vertical) return;
    _offset.value = metrics.pixels.clamp(0, TabCoverBackdrop.fadeDistance);
  }

  @override
  Widget build(BuildContext context) {
    _scheduleAnchorMeasure();
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: TabCoverBackdrop.height,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: widget.dimmed ? 0.7 : 0),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                builder: (context, dim, art) => ValueListenableBuilder<double>(
                  valueListenable: _offset,
                  builder: (context, offset, _) => _Veiled(
                    veil:
                        1 -
                        (1 - dim) *
                            (1 - offset / TabCoverBackdrop.fadeDistance),
                    child: art!,
                  ),
                ),
                child: RepaintBoundary(
                  child: ClipRect(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        height: _artHeight,
                        width: double.infinity,
                        child: widget.picture,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: NotificationListener<ScrollMetricsNotification>(
              onNotification: _onMetrics,
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}

/// Fades [child] into the page by covering it with the page's own color, as
/// opaque as [veil] (0–1): the same look as an `Opacity` over black, without
/// the layer that one fills on every frame. Not painted at all once covered.
class _Veiled extends StatelessWidget {
  const _Veiled({required this.veil, required this.child});

  final double veil;
  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: veil < 1,
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        color: AppTheme.amoledBlack.withValues(alpha: veil),
      ),
      child: child,
    ),
  );
}
