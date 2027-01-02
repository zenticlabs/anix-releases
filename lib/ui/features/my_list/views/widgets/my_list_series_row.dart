import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/view_models/planned_additions.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_opening.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_short_name.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The completed titles of a series in one row. A tap opens all of its titles
/// under it: each slice of the cover flies to its own.
class MyListSeriesRow extends StatefulWidget {
  const MyListSeriesRow({
    super.key,
    required this.group,
    required this.planned,
    required this.isOpen,
    this.layout = ListViewMode.list,
    required this.onToggle,
    required this.onOpenSeries,
    required this.onEdit,
    required this.onOpenDetails,
    required this.onPlan,
    required this.onUndoPlan,
  });

  final SeriesGroup group;
  final PlannedAdditions planned;
  final bool isOpen;
  final ListViewMode layout;
  final ValueChanged<bool> onToggle;

  /// The page of the series, which opens out of the row of the given context.
  final void Function(BuildContext row) onOpenSeries;
  final ValueChanged<MediaListEntry> onEdit;
  final ValueChanged<Media> onOpenDetails;
  final ValueChanged<Media> onPlan;
  final ValueChanged<int> onUndoPlan;

  @override
  State<MyListSeriesRow> createState() => _MyListSeriesRowState();
}

class _MyListSeriesRowState extends State<MyListSeriesRow> {
  late final _link = SeriesLink(isOpen: widget.isOpen);

  SeriesGroup get _group => widget.group;
  bool get _isCompact => widget.layout == ListViewMode.compact;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      ValueListenableBuilder(
        valueListenable: _link.opening,
        builder: (context, opening, _) => _row(opening),
      ),
      MyListSeriesOpening(
        group: _group,
        planned: widget.planned,
        link: _link,
        isOpen: widget.isOpen,
        layout: widget.layout,
        onEdit: widget.onEdit,
        onOpenDetails: widget.onOpenDetails,
        onPlan: widget.onPlan,
        onUndoPlan: widget.onUndoPlan,
      ),
    ],
  );

  Widget _row(({bool isClosed, double turn}) opening) => SeriesSpots(
    cardRadius: widget.layout.rowCoverRadius,
    child: Builder(
      builder: (context) => MyListPress(
        child: Semantics(
          button: true,
          expanded: widget.isOpen,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              unawaited(HapticFeedback.selectionClick());
              widget.onToggle(!widget.isOpen);
            },
            child: Padding(
              padding: const EdgeInsets.only(left: 20),
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: _group.title.userPreferred,
                    child: GestureDetector(
                      onTap: () => widget.onOpenSeries(context),
                      child: SizedBox.fromSize(
                        size: widget.layout.rowCover,
                        child: MyListFollow.cover(
                          child: MyListSeriesCover(
                            group: _group,
                            link: _link,
                            isOut: widget.isOpen || !opening.isClosed,
                            radius: widget.layout.rowCoverRadius,
                            spine: _isCompact ? 7 : 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: _isCompact ? 15 : 16),
                  Expanded(child: _words(context)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 28, 0),
                    child: Transform.rotate(
                      angle: math.pi * opening.turn,
                      child: const MyListIcon(
                        MyListGlyph.down,
                        color: HorizonColors.textSoft,
                        line: 1.6,
                      ),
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

  Widget _words(BuildContext context) {
    final l10n = context.l10n;
    final entries = [for (final part in _group.completed) part.entry!];
    final hours = ListTime.hoursSeen(entries);
    final missing = _group.parts
        .where(
          (part) =>
              part.media.isReleased &&
              (part.entry == null || widget.planned.isLeaving(part.media.id)) &&
              !widget.planned.isAdded(part.media.id),
        )
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isCompact)
          MyListShortName(
            _group.title.userPreferred,
            style: MyListRow.nameStyle.copyWith(
              fontSize: widget.layout.rowNameSize,
            ),
          )
        else
          Text(
            _group.title.userPreferred,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: MyListRow.nameStyle,
          ),
        SizedBox(height: _isCompact ? 3 : 4.6),
        MyListRowLine(
          entry: _group.asEntry,
          isShort: _isCompact,
          words: [
            if (_isCompact && missing > 0)
              l10n.countToWatch(missing)
            else
              seriesCountText(l10n, _group),
            if (hours > 0 && !_isCompact) l10n.hoursCount(hours),
          ].join('  •  '),
        ),
        if (missing > 0 && !_isCompact) ...[
          const SizedBox(height: 3),
          Text(
            l10n.countToWatch(missing),
            style: MyListRowLine.style.copyWith(
              color: HorizonColors.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
