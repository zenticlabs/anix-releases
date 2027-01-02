import 'package:anix/ui/core/tabs/face_fan.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// The people on a tab's top, up to three in a group. They take the same place however many they are,
/// so that the titles beside them never move.
class TabFaces extends StatelessWidget {
  const TabFaces({super.key, required this.urls, this.onTap, this.label});

  final List<String?> urls;
  final VoidCallback? onTap;

  /// What a tap does, for screen readers.
  final String? label;

  /// As the viewer's own on My List.
  static const double _side = 84;
  static const double _ring = 3;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: SizedBox.square(
        dimension: _side,
        child: switch (urls.length) {
          0 => null,
          1 => FaceFan(urls: urls, size: const Size.square(_side), step: 0),
          2 => _group(const [(0, 0, 54), (30, 30, 54)]),
          _ => _group(const [(19, 0, 46), (0, 38, 46), (38, 38, 46)]),
        },
      ),
    ),
  );

  /// Each face at its left, top and size, the first over the others.
  Widget _group(List<(double, double, double)> places) => Stack(
    clipBehavior: Clip.none,
    children: [
      for (final (i, (left, top, size))
          in places.indexed.toList().reversed) ...[
        Positioned(
          left: left - _ring,
          top: top - _ring,
          width: size + _ring * 2,
          height: size + _ring * 2,
          child: const DecoratedBox(
            decoration: ShapeDecoration(
              color: AppTheme.amoledBlack,
              shape: CircleBorder(),
            ),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          child: MediaCover.avatar(imageUrl: urls[i], size: size),
        ),
      ],
    ],
  );
}
