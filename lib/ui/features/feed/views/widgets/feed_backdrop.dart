import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:flutter/material.dart';

/// The art behind the top of the Feed: the cover of [media], the title in
/// front in the row below, whose card shows its banner. A title without a
/// banner has its cover on the card, so it gets a pattern of the app's icons,
/// as no title does (nor the Feed while it loads): the same image never
/// shows twice.
class FeedBackdrop extends StatelessWidget {
  const FeedBackdrop({super.key, required this.media});

  static const double _height = 300;

  final Media? media;

  @override
  Widget build(BuildContext context) {
    final cover = media?.bannerImage == null ? null : media?.bestCover;
    final still = MediaQuery.disableAnimationsOf(context);
    return Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: _height + MediaQuery.paddingOf(context).top,
        child: AnimatedSwitcher(
          duration: still ? Duration.zero : const Duration(milliseconds: 320),
          child: cover == null
              ? const FeedPattern()
              : TopPicture(
                  url: cover,
                  quiet: true,
                  lift: true,
                  // Faces are in the upper half of most covers.
                  alignment: const Alignment(0, -0.5),
                ),
        ),
      ),
    );
  }
}

/// Faint scattered icons that fade out downwards.
class FeedPattern extends StatelessWidget {
  const FeedPattern({super.key});

  static const _icons = [
    AppIcons.heartOutline,
    AppIcons.comment,
    AppIcons.play,
    AppIcons.starOutline,
    AppIcons.anime,
    AppIcons.manga,
    AppIcons.bellOutline,
  ];

  @override
  Widget build(BuildContext context) {
    final random = math.Random(4);
    final columns = (MediaQuery.sizeOf(context).width / 56).ceil() + 1;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var row = 0; row < 7; row++)
          for (var column = 0; column < columns; column++)
            Positioned(
              left: column * 56 - 24 + (row.isOdd ? 28 : 0),
              top: row * 50 - 12,
              child: Transform.rotate(
                angle: (random.nextDouble() - 0.5) * 0.84,
                child: Icon(
                  _icons[(row * 3 + column) % _icons.length],
                  size: 24.0 + random.nextInt(3) * 3,
                  color: AppTheme.textPrimary.withValues(alpha: 0.13),
                ),
              ),
            ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.36, 0.72, 1],
              colors: [
                for (final alpha in const [0.0, 0.25, 0.75, 1.0])
                  AppTheme.amoledBlack.withValues(alpha: alpha),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
