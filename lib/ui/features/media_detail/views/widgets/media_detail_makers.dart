import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_pill.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// Someone or some company behind a title.
typedef MediaMaker = ({String name, bool isMain, VoidCallback onTap});

/// Who made the title (studio and producers, or the authors): the ones that
/// fit in a row, the main ones tinted, and "+4" for the others.
class MediaDetailMakers extends StatefulWidget {
  const MediaDetailMakers({
    super.key,
    required this.title,
    required this.makers,
    required this.accent,
  });

  final String title;
  final List<MediaMaker> makers;
  final Color accent;

  @override
  State<MediaDetailMakers> createState() => _MediaDetailMakersState();
}

class _MediaDetailMakersState extends State<MediaDetailMakers> {
  bool _showsAll = false;

  MediaDetailPill _more(int count) => MediaDetailPill(
    label: '+$count',
    semanticLabel: context.l10n.showMoreCount(count),
    onTap: () => setState(() => _showsAll = true),
  );

  @override
  Widget build(BuildContext context) {
    final pills = [
      for (final maker in widget.makers)
        MediaDetailPill(
          label: maker.name,
          tint: maker.isMain ? widget.accent : null,
          onTap: maker.onTap,
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final widths = [for (final pill in pills) pill.widthIn(context)];
        int fitting(double width) => countInRows(
          widths,
          maxWidth: width,
          rows: 1,
          spacing: MediaDetailPill.spacing,
        );
        var shown = _showsAll ? pills.length : fitting(constraints.maxWidth);
        if (shown < pills.length) {
          // Room for "+n" at the end of the row.
          shown = fitting(
            constraints.maxWidth -
                _more(pills.length).widthIn(context) -
                MediaDetailPill.spacing,
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MediaDetailSectionHeader(title: widget.title),
            Wrap(
              spacing: MediaDetailPill.spacing,
              children: [
                ...pills.take(shown),
                if (shown < pills.length) _more(pills.length - shown),
              ],
            ),
          ],
        );
      },
    );
  }
}
