import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// A titled row that scrolls sideways up to the screen's edges, its first
/// item in line with the page's text.
class MediaDetailSideRow extends StatelessWidget {
  const MediaDetailSideRow({
    super.key,
    required this.title,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
    this.topGap = 24,
    this.spacing = 12,
  });

  final String title;
  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double topGap;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    const inset = EdgeInsets.symmetric(horizontal: mediaDetailInset);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: topGap),
        Padding(padding: inset, child: MediaDetailSectionTitle(title)),
        const SizedBox(height: 12),
        SizedBox(
          height: height,
          child: ListView.separated(
            padding: inset,
            scrollDirection: Axis.horizontal,
            itemCount: itemCount,
            separatorBuilder: (_, _) => SizedBox(width: spacing),
            itemBuilder: itemBuilder,
          ),
        ),
      ],
    );
  }
}
