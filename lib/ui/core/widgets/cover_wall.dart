import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Tilted wall of cover art, the backdrop of the onboarding hero. Tiles without
/// a cover show a gradient from [_palette].
class CoverWall extends StatelessWidget {
  const CoverWall({super.key, required this.urls});

  final List<String> urls;

  static const _palette = <List<Color>>[
    [Color(0xFF3DB4F2), Color(0xFF123A5C)],
    [Color(0xFFF5A623), Color(0xFF5A3A0A)],
    [Color(0xFFE5484D), Color(0xFF4A1418)],
    [Color(0xFF8B8BF5), Color(0xFF26265A)],
    [Color(0xFF2FBF8F), Color(0xFF0E3D2E)],
    [Color(0xFFF4F4F5), Color(0xFF3F3F46)],
  ];

  static const _tileW = 74.0;
  static const _tileH = 106.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rows = (constraints.maxHeight / 118).ceil() + 2;
        final cols = (constraints.maxWidth / 84).ceil() + 2;
        final tiles = <Widget>[];
        var i = 0;
        for (var row = 0; row < rows; row++) {
          for (var col = 0; col < cols; col++) {
            final colors = _palette[(row * 2 + col) % _palette.length];
            final url = urls.isEmpty ? null : urls[i % urls.length];
            i++;
            tiles.add(
              Positioned(
                left: -60.0 + col * 84 + (row.isOdd ? 42 : 0),
                top: -40.0 + row * 118,
                width: _tileW,
                height: _tileH,
                child: _CoverTile(colors: colors, url: url),
              ),
            );
          }
        }
        return OverflowBox(
          maxWidth: constraints.maxWidth + 80,
          maxHeight: constraints.maxHeight + 80,
          child: Transform.rotate(
            angle: -10 * math.pi / 180,
            child: Opacity(
              opacity: 0.55,
              child: Stack(clipBehavior: Clip.none, children: tiles),
            ),
          ),
        );
      },
    );
  }
}

class _CoverTile extends StatelessWidget {
  const _CoverTile({required this.colors, required this.url});

  final List<Color> colors;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final placeholder = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: url == null
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url!,
              fit: BoxFit.cover,
              // Tiles are small: decode at their size, not the full cover.
              memCacheWidth:
                  (CoverWall._tileW * MediaQuery.devicePixelRatioOf(context))
                      .round(),
              fadeInDuration: const Duration(milliseconds: 400),
              placeholder: (_, _) => placeholder,
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
