import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// The covers of a deck of several titles, filling a card's cover area: four
/// in a grid, or three with the first one across the top.
class FeedDeckMosaic extends StatelessWidget {
  const FeedDeckMosaic({super.key, required this.media});

  /// Three or more; the first four are shown.
  final List<Media> media;

  static const double _gap = 2;

  Widget _cover(Media media) => Expanded(
    child: MediaCover(
      imageUrl: media.bestCover,
      coverColorHex: media.coverColorHex,
      borderRadius: 0,
    ),
  );

  Widget _row(List<Media> media) => Expanded(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, m) in media.indexed) ...[
          if (i > 0) const SizedBox(width: _gap),
          _cover(m),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shown = media.take(4).toList();
    final topCount = shown.length - 2;
    return ExcludeSemantics(
      child: Column(
        children: [
          _row(shown.sublist(0, topCount)),
          const SizedBox(height: _gap),
          _row(shown.sublist(topCount)),
        ],
      ),
    );
  }
}
