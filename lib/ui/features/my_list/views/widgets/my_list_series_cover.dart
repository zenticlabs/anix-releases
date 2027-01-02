import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_opening.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';

/// The cover of a series: its first title's, with the edges of the next ones.
/// While they are [isOut], under the series, the first is there alone.
class MyListSeriesCover extends StatelessWidget {
  const MyListSeriesCover({
    super.key,
    required this.group,
    required this.link,
    required this.isOut,
    required this.radius,
    this.spine = 10,
  });

  final SeriesGroup group;
  final SeriesLink link;
  final bool isOut;
  final double radius;
  final double spine;

  static const double _gap = 2;

  @override
  Widget build(BuildContext context) {
    final shown = group.completed.take(SeriesLink.maxSlices).toList();
    Widget picture(Media media) => MediaCover(
      imageUrl: media.bestCover,
      coverColorHex: media.coverColorHex,
      decodeWidth: MyListRow.decodeWidth(context),
      borderRadius: 0,
      hero: false,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Its slices are on their way: the first cover stays, whole.
          Visibility.maintain(
            visible: !isOut,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, part) in shown.indexed) ...[
                  if (i > 0) const SizedBox(width: _gap),
                  Expanded(
                    flex: i == 0 ? 1 : 0,
                    child: SizedBox(
                      key: link.slices[i],
                      width: i == 0 ? null : spine,
                      child: SeriesSpot(
                        id: part.media.id,
                        child: picture(part.media),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isOut) picture(shown.first.media),
        ],
      ),
    );
  }
}
