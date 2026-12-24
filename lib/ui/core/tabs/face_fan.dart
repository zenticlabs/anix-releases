import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Up to three round faces overlapping, the first one on top.
class FaceFan extends StatelessWidget {
  const FaceFan({
    super.key,
    required this.urls,
    required this.size,
    required this.step,
  });

  final List<String?> urls;
  final Size size;
  final double step;

  static const double _ring = 3;

  @override
  Widget build(BuildContext context) {
    final shown = urls.take(3).toList();
    final radius = size.height / 2;
    return SizedBox(
      width: size.width + step * (shown.length - 1).clamp(0, 2),
      height: size.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, url) in shown.indexed.toList().reversed) ...[
            Positioned(
              left: step * i - _ring,
              top: -_ring,
              width: size.width + _ring * 2,
              height: size.height + _ring * 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.amoledBlack,
                  borderRadius: BorderRadius.circular(radius + _ring),
                ),
              ),
            ),
            Positioned(
              left: step * i,
              child: MediaCover(
                imageUrl: url,
                width: size.width,
                height: size.height,
                borderRadius: radius,
                hero: false,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
