import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// What the boxes of a skeleton pulse between.
typedef SkeletonColors = ({Color base, Color highlight});

const SkeletonColors _pageColors = (
  base: AppTheme.skeletonBase,
  highlight: AppTheme.skeletonHighlight,
);

class _SkeletonPulseScope extends InheritedWidget {
  const _SkeletonPulseScope({
    required this.animation,
    required this.colors,
    required super.child,
  });

  final Animation<double> animation;
  final SkeletonColors colors;

  static _SkeletonPulseScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonPulseScope>();

  @override
  bool updateShouldNotify(_SkeletonPulseScope oldWidget) =>
      animation != oldWidget.animation || colors != oldWidget.colors;
}

/// Provides a single shared [AnimationController] for all [SkeletonBox]
/// descendants so skeleton screens only drive one ticker per frame.
class SkeletonScope extends StatefulWidget {
  const SkeletonScope({
    super.key,
    this.colors = _pageColors,
    required this.child,
  });

  final SkeletonColors colors;
  final Widget child;

  @override
  State<SkeletonScope> createState() => _SkeletonScopeState();
}

class _SkeletonScopeState extends State<SkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SkeletonPulseScope(
      animation: _controller,
      colors: widget.colors,
      // Saved data takes a moment to be read: the placeholder comes in late
      // and softly, so it doesn't flash before it.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 320),
        curve: const Interval(0.4, 1),
        builder: (context, opacity, child) =>
            Opacity(opacity: opacity, child: child),
        child: widget.child,
      ),
    );
  }
}

/// Pulsing box for skeleton loading states. A side that isn't given takes all
/// the room there is, or none where that is endless.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 10,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scope = _SkeletonPulseScope.maybeOf(context);
    return SizedBox(
      width: width,
      height: height,
      child: LimitedBox(
        maxWidth: 0,
        maxHeight: 0,
        child: CustomPaint(
          size: Size.infinite,
          painter: _SkeletonBoxPainter(
            pulse: scope?.animation ?? kAlwaysDismissedAnimation,
            colors: scope?.colors ?? _pageColors,
            borderRadius: borderRadius,
          ),
        ),
      ),
    );
  }
}

/// Repaints with the pulse, so a frame of it builds no widget.
class _SkeletonBoxPainter extends CustomPainter {
  const _SkeletonBoxPainter({
    required this.pulse,
    required this.colors,
    required this.borderRadius,
  }) : super(repaint: pulse);

  final Animation<double> pulse;
  final SkeletonColors colors;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(borderRadius)),
    Paint()..color = Color.lerp(colors.base, colors.highlight, pulse.value)!,
  );

  @override
  bool shouldRepaint(_SkeletonBoxPainter oldDelegate) =>
      pulse != oldDelegate.pulse ||
      colors != oldDelegate.colors ||
      borderRadius != oldDelegate.borderRadius;
}

class DiscoverShowcaseSkeleton extends StatelessWidget {
  const DiscoverShowcaseSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(height: 24),
        itemBuilder: (context, sectionIndex) {
          if (sectionIndex == 0) return const _HeroSkeleton();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SkeletonBox(width: 150, height: 20, borderRadius: 6),
              const SizedBox(height: 12),
              SizedBox(
                height: 226,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, _) => const SizedBox(
                    width: 126,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AspectRatio(
                          aspectRatio: 0.70,
                          child: SkeletonBox(borderRadius: 13),
                        ),
                        SizedBox(height: 8),
                        SkeletonBox(width: 108, height: 13, borderRadius: 5),
                        SizedBox(height: 5),
                        SkeletonBox(width: 68, height: 11, borderRadius: 5),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Where Explore's top goes.
class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SkeletonBox(width: 118, height: 88, borderRadius: 12),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 190, height: 24, borderRadius: 6),
              SizedBox(height: 10),
              SkeletonBox(width: 120, height: 12, borderRadius: 5),
            ],
          ),
        ),
      ],
    ),
  );
}

class DiscoverGridSkeleton extends StatelessWidget {
  const DiscoverGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 14,
          crossAxisSpacing: 11,
          childAspectRatio: 0.50,
        ),
        itemCount: 9,
        itemBuilder: (context, _) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 0.70,
              child: SkeletonBox(borderRadius: 13),
            ),
            SizedBox(height: 7),
            SkeletonBox(height: 12, borderRadius: 5),
            SizedBox(height: 4),
            SkeletonBox(width: 58, height: 10, borderRadius: 5),
          ],
        ),
      ),
    );
  }
}

class CoverCardListSkeleton extends StatelessWidget {
  const CoverCardListSkeleton({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var i = 0; i < itemCount; i++) const CoverCardSkeleton(),
        ],
      ),
    );
  }
}

/// A card with a cover at its left edge.
class CoverCardSkeleton extends StatelessWidget {
  const CoverCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    height: 142,
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    decoration: AppTheme.coverCardDecoration(),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SkeletonBox(width: 98, borderRadius: 0),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 180, height: 15, borderRadius: 5),
                SizedBox(height: 9),
                SkeletonBox(width: 130, height: 11, borderRadius: 5),
                Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: SkeletonBox(width: 64, height: 13, borderRadius: 5),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Placeholder for lists of rows between hairlines (notifications, calendar);
/// [leadingWidth] keeps room for a column before the cover.
class RowListSkeleton extends StatelessWidget {
  const RowListSkeleton({super.key, this.leadingWidth = 0});

  final double leadingWidth;

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 10,
        itemBuilder: (context, _) => Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
          ),
          child: Row(
            children: [
              if (leadingWidth > 0) ...[
                SkeletonBox(width: leadingWidth, height: 14, borderRadius: 5),
                const SizedBox(width: 12),
              ],
              const SkeletonBox(width: 46, height: 62, borderRadius: 8),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 14, borderRadius: 5),
                    SizedBox(height: 8),
                    SkeletonBox(width: 96, height: 11, borderRadius: 5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 48, 16, 32),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          Center(child: SkeletonBox(width: 108, height: 108, borderRadius: 54)),
          SizedBox(height: 20),
          Center(child: SkeletonBox(width: 120, height: 20, borderRadius: 6)),
          SizedBox(height: 12),
          Center(child: SkeletonBox(width: 180, height: 13, borderRadius: 5)),
          SizedBox(height: 62),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: SkeletonBox(width: 118, height: 46, borderRadius: 23),
              ),
              SizedBox(width: 8),
              Flexible(
                child: SkeletonBox(width: 134, height: 46, borderRadius: 23),
              ),
              SizedBox(width: 8),
              Flexible(
                child: SkeletonBox(width: 72, height: 46, borderRadius: 23),
              ),
            ],
          ),
          SizedBox(height: 20),
          SkeletonBox(height: 150, borderRadius: 18),
          SizedBox(height: 14),
          SkeletonBox(height: 240, borderRadius: 18),
        ],
      ),
    );
  }
}
