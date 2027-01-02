import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/delayed_entrance.dart';
import 'package:flutter/material.dart';

/// Each thing the news tell, in this order.
enum NewsPage { rework, list, duel, aniXForum }

/// The picture of one [page]: the part of the app that changed jumps out of
/// the phone, over the color of the page, with its own Suri. The places are on a
/// screen 390 wide whose foot is the button's edge.
class NewsScene extends StatelessWidget {
  const NewsScene(this.page, {super.key});

  final NewsPage page;

  static const double _width = 390;

  /// Up to the phone's top, a little turned.
  static const double _height = 534;

  @override
  Widget build(BuildContext context) => FittedBox(
    alignment: Alignment.bottomCenter,
    child: SizedBox(
      width: _width,
      height: _height,
      // The colors run off the screen's sides, whatever its shape.
      child: Stack(
        clipBehavior: Clip.none,
        children: switch (page) {
          NewsPage.rework => _rework(context),
          _ => _change(context),
        },
      ),
    ),
  );

  /// The app's tabs as a list to go through: the ready one is checked.
  List<Widget> _rework(BuildContext context) {
    final l10n = context.l10n;
    return [
      const _Disc(AppTheme.brandDeepSky, size: 500, x: 195, bottom: 168),
      const _Disc(
        AppTheme.brandSky,
        size: 390,
        x: 195,
        bottom: 168,
        delay: 120,
      ),
      const _Cross(AppTheme.brandSun, left: 28, bottom: 232, size: 26),
      const _Cross(
        AppTheme.brandSun,
        left: 332,
        bottom: 190,
        size: 34,
        delay: 650,
      ),
      _Tab(
        AppIcons.navList,
        l10n.navList,
        isReady: true,
        left: 20,
        top: 14,
        degrees: -3,
        delay: 350,
      ),
      _Tab(
        AppIcons.navExploreOutline,
        l10n.navExplore,
        left: 200,
        top: 8,
        degrees: 2,
        delay: 500,
      ),
      _Tab(
        AppIcons.navFeedOutline,
        l10n.navFeed,
        left: 24,
        top: 136,
        degrees: 2,
        delay: 600,
      ),
      _Tab(
        AppIcons.person,
        l10n.navProfile,
        left: 204,
        top: 130,
        degrees: -2,
        delay: 700,
      ),
      const _Suri('s-rework', left: 65, width: 260, height: 282),
    ];
  }

  List<Widget> _change(BuildContext context) {
    final language = context.l10n.localeName.split('_').first;
    return switch (page) {
      NewsPage.rework => const [],
      NewsPage.list => [
        const _Disc(AppTheme.brandSun, size: 440, x: 226, bottom: 208),
        _Phone('list-$language', left: 30, degrees: -4),
        _Piece(
          'p-row-$language',
          left: 22,
          top: 330,
          width: 346,
          height: 151,
          degrees: -3,
        ),
        const _Suri('s-list', left: 168, width: 214, height: 220),
      ],
      NewsPage.duel => [
        const _Disc(AppTheme.brandSky, size: 440, x: 164, bottom: 208),
        // Further down the screen, where the sheet begins.
        _Phone('duel-$language', left: 98, degrees: 4, up: 196),
        const _Piece(
          'p-c1',
          left: 22,
          top: 336,
          width: 172,
          height: 242,
          degrees: -7,
        ),
        _Piece(
          'p-c2-$language',
          left: 200,
          top: 358,
          width: 172,
          height: 242,
          degrees: 6,
          delay: 1150,
        ),
        const _Suri('s-duel', left: 97, width: 196, height: 192),
      ],
      NewsPage.aniXForum => [
        const _Disc(AppTheme.brandSun, size: 440, x: 226, bottom: 208),
        _Phone('anix-$language', left: 64, degrees: -3),
        _Piece(
          'p-types-$language',
          left: 20,
          top: 358,
          width: 350,
          height: 200,
          degrees: -2,
        ),
        const _Suri('s-anix', left: 158, width: 210, height: 173),
      ],
    };
  }

  /// Where the picture begins on the prototype's screen.
  static const double _top = 194;

  static double _turn(double degrees) => degrees * math.pi / 180;

  static String _asset(String name) => 'assets/images/news/$name.webp';
}

/// A round of color, [bottom] from the foot to its middle.
class _Disc extends StatelessWidget {
  const _Disc(
    this.color, {
    required this.size,
    required this.x,
    required this.bottom,
    this.delay = 0,
  });

  final Color color;
  final double size;
  final double x;
  final double bottom;
  final int delay;

  @override
  Widget build(BuildContext context) => Positioned(
    left: x - size / 2,
    bottom: bottom - size / 2,
    width: size,
    height: size,
    child: DelayedEntrance(
      delay: Duration(milliseconds: delay),
      duration: const Duration(milliseconds: 600),
      curve: const Cubic(0.2, 1.3, 0.4, 1),
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );
}

/// Suri's earring, spinning into the air.
class _Cross extends StatelessWidget {
  const _Cross(
    this.color, {
    required this.left,
    required this.bottom,
    required this.size,
    this.delay = 550,
  });

  final Color color;
  final double left;
  final double bottom;
  final double size;
  final int delay;

  @override
  Widget build(BuildContext context) {
    Widget arm(double turns) => RotationTransition(
      turns: AlwaysStoppedAnimation(turns),
      child: Center(
        child: SizedBox(
          width: size * 1.1,
          height: size * 0.3,
          child: ColoredBox(color: color),
        ),
      ),
    );
    return Positioned(
      left: left,
      bottom: bottom,
      width: size,
      height: size,
      child: DelayedEntrance(
        delay: Duration(milliseconds: delay),
        duration: const Duration(milliseconds: 700),
        curve: const Cubic(0.2, 1.5, 0.4, 1),
        builder: (_, t, child) => Transform.rotate(
          angle: NewsScene._turn(-200 * (1 - t)),
          child: Transform.scale(scale: t, child: child),
        ),
        child: Stack(children: [arm(0.125), arm(-0.125)]),
      ),
    );
  }
}

/// A tab of the app as a tile: the one that [isReady] lit and checked.
class _Tab extends StatelessWidget {
  const _Tab(
    this.icon,
    this.name, {
    required this.left,
    required this.top,
    required this.degrees,
    required this.delay,
    this.isReady = false,
  });

  final IconData icon;
  final String name;
  final double left;
  final double top;
  final double degrees;
  final int delay;
  final bool isReady;

  @override
  Widget build(BuildContext context) {
    final color = isReady ? AppTheme.brandInk : HorizonColors.textSoft;
    return Positioned(
      left: left,
      top: top,
      width: 166,
      height: 110,
      child: DelayedEntrance(
        delay: Duration(milliseconds: delay),
        duration: const Duration(milliseconds: 500),
        curve: const Cubic(0.2, 1.5, 0.4, 1),
        builder: (_, t, child) => Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.rotate(
            angle: NewsScene._turn(degrees),
            child: Transform.scale(scale: 0.55 + 0.45 * t, child: child),
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isReady ? AppTheme.brandSun : HorizonColors.control,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.amoledBlack,
              width: 4,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, size: 30, color: color),
                    Icon(
                      isReady ? AppIcons.checkCircle : AppIcons.radioOff,
                      size: 24,
                      color: isReady ? color : HorizonColors.textFaint,
                    ),
                  ],
                ),
                // The picture grows with the screen, not with the letters.
                Text(
                  name,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    letterSpacing: -0.4,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's screen in a phone, which swings up into its place.
class _Phone extends StatelessWidget {
  const _Phone(
    this.screen, {
    required this.left,
    required this.degrees,
    this.up = 0,
  });

  final String screen;
  final double left;
  final double degrees;

  /// How much of the screen's top is left out.
  final double up;

  static const double _edge = 5;
  static const _size = Size(262, 568);

  @override
  Widget build(BuildContext context) => Positioned(
    left: left,
    top: 204 - NewsScene._top,
    width: _size.width,
    height: _size.height,
    child: DelayedEntrance(
      delay: const Duration(milliseconds: 100),
      duration: const Duration(milliseconds: 600),
      curve: const Cubic(0.2, 1.1, 0.4, 1),
      builder: (_, t, child) => Transform.translate(
        offset: Offset(0, 620 * (1 - t)),
        child: Transform.rotate(
          angle: NewsScene._turn(degrees + 14 * (1 - t)),
          child: child,
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: HorizonColors.controlSelected,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_edge),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30 - _edge),
            child: ColoredBox(
              color: HorizonColors.page,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: -up,
                    child: Image.asset(
                      NewsScene._asset(screen),
                      fit: BoxFit.fitWidth,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What changed, out of the phone.
class _Piece extends StatelessWidget {
  const _Piece(
    this.picture, {
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.degrees,
    this.delay = 950,
  });

  final String picture;
  final double left;
  final double top;
  final double width;
  final double height;
  final double degrees;
  final int delay;

  static const double _edge = 4;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left - _edge,
    top: top - NewsScene._top - _edge,
    width: width + 2 * _edge,
    height: height + 2 * _edge,
    child: DelayedEntrance(
      delay: Duration(milliseconds: delay),
      duration: const Duration(milliseconds: 550),
      curve: const Cubic(0.2, 1.6, 0.4, 1),
      builder: (_, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.rotate(
          angle: NewsScene._turn(degrees),
          child: Transform.scale(scale: 0.55 + 0.45 * t, child: child),
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.amoledBlack,
          borderRadius: BorderRadius.circular(18 + _edge),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_edge),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(NewsScene._asset(picture), fit: BoxFit.cover),
          ),
        ),
      ),
    ),
  );
}

/// On the button's edge, a little up and down once there.
class _Suri extends StatefulWidget {
  const _Suri(
    this.pose, {
    required this.left,
    required this.width,
    required this.height,
  });

  final String pose;
  final double left;
  final double width;
  final double height;

  @override
  State<_Suri> createState() => _SuriState();
}

class _SuriState extends State<_Suri> with SingleTickerProviderStateMixin {
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: widget.left,
    // Her foot stays behind the button's edge as she moves.
    bottom: -8,
    width: widget.width,
    height: widget.height,
    child: DelayedEntrance(
      delay: const Duration(milliseconds: 150),
      duration: const Duration(milliseconds: 600),
      curve: const Cubic(0.2, 1.35, 0.4, 1),
      builder: (_, t, child) => FractionalTranslation(
        translation: Offset(0, 1.2 * (1 - t)),
        child: child,
      ),
      child: AnimatedBuilder(
        animation: _breath,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, -5 * Curves.easeInOut.transform(_breath.value)),
          child: child,
        ),
        child: Image.asset(
          NewsScene._asset(widget.pose),
          alignment: Alignment.bottomCenter,
        ),
      ),
    ),
  );
}
