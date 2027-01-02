import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_undo_pill.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A title of a series under the series' row: smaller, its words in the column
/// of the names. What the viewer has not planned yet has a button that does.
class MyListSeriesPart extends StatefulWidget {
  const MyListSeriesPart({
    super.key,
    required this.part,
    required this.entry,
    this.layout = ListViewMode.list,
    required this.aroundCover,
    required this.aroundWords,
    required this.onTap,
    required this.onOpenDetails,
    this.onPlan,
    this.onUndo,
  });

  final SeriesPart part;

  /// Where it is on the viewer's list; null when it is not, or only just.
  final MediaListEntry? entry;
  final ListViewMode layout;

  /// How each side comes in as the series opens.
  final Widget Function(Widget child) aroundCover;
  final Widget Function(Widget child) aroundWords;
  final VoidCallback onTap;
  final VoidCallback onOpenDetails;
  final VoidCallback? onPlan;

  /// It was just planned.
  final VoidCallback? onUndo;

  @override
  State<MyListSeriesPart> createState() => _MyListSeriesPartState();
}

class _MyListSeriesPartState extends State<MyListSeriesPart> {
  final _undoKey = GlobalKey();

  void _tap(TapUpDetails details) {
    if (widget.onUndo case final onUndo?
        when MyListUndoPill.isHit(_undoKey, details.globalPosition)) {
      unawaited(HapticFeedback.selectionClick());
      return onUndo();
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) => MyListPress(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: _tap,
      child: Padding(
        padding: EdgeInsets.only(
          // Under covers, it starts where they do.
          left: widget.layout.hasCards ? 40 : 20,
          bottom: widget.layout.partGap,
        ),
        child: Row(
          children: [
            _cover(context),
            const SizedBox(width: 16),
            Expanded(child: widget.aroundWords(_words(context))),
            if (widget.onPlan case final onPlan?)
              widget.aroundWords(_planButton(context, onPlan))
            else
              const SizedBox(width: 20),
          ],
        ),
      ),
    ),
  );

  Widget _cover(BuildContext context) {
    final media = widget.part.media;
    return Semantics(
      button: true,
      label: media.title.userPreferred,
      child: GestureDetector(
        onTap: widget.onOpenDetails,
        child: widget.aroundCover(
          SizedBox.fromSize(
            size: widget.layout.partCover,
            child: MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              // The picture its slice already has.
              decodeWidth: MyListRow.decodeWidth(context),
              borderRadius: 8,
            ),
          ),
        ),
      ),
    );
  }

  Widget _words(BuildContext context) {
    final entry = widget.entry;
    final isCompact = widget.layout == ListViewMode.compact;
    final note = entry?.status == MediaListStatus.completed && !isCompact
        ? myListNote(entry!)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          seriesPartName(context.l10n, widget.part),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: MyListRow.nameStyle.copyWith(fontSize: 15),
        ),
        const SizedBox(height: 3),
        if (entry != null && entry.status == MediaListStatus.completed)
          MyListRowLine(entry: entry, isShort: isCompact)
        else
          _elsewhere(context),
        if (note != null)
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: MyListRowLine.style.copyWith(color: HorizonColors.textDim),
          ),
      ],
    );
  }

  /// Which other list it is on, or what it is when it is on none.
  Widget _elsewhere(BuildContext context) {
    final l10n = context.l10n;
    final media = widget.part.media;
    final entry = widget.entry;
    final status = widget.onUndo == null
        ? entry?.status
        : MediaListStatus.planning;
    final progress = entry == null || entry.progress == 0
        ? null
        : myListProgress(l10n, entry);
    final what = progress != null
        ? '${progress.before}${progress.number}${progress.after}'
        : !media.isReleased
        ? media.premiereLabel(l10n) ?? l10n.comingSoon
        : media.format == 'MOVIE' || media.episodes == null
        ? media.formatLabel(l10n)
        : l10n.seriesEpisodes(media.episodes!);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text.rich(
            TextSpan(
              children: [
                if (status != null)
                  TextSpan(
                    text: status.labelFor(l10n, media.type),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: HorizonColors.accent,
                    ),
                  ),
                // "Undo" takes the place of what the title is.
                if (widget.onUndo == null) ...[
                  if (status != null) MyListRowLine.dot,
                  TextSpan(text: what),
                ],
              ],
            ),
            maxLines: 1,
            style: MyListRowLine.style,
          ),
          if (widget.onUndo case final onUndo?)
            MyListUndoPill(onUndo, boxKey: _undoKey),
        ],
      ),
    );
  }

  Widget _planButton(BuildContext context, VoidCallback onPlan) => Semantics(
    button: true,
    label: context.l10n.addToPlanningHint(
      widget.part.media.title.userPreferred,
    ),
    excludeSemantics: true,
    onTap: onPlan,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        unawaited(HapticFeedback.lightImpact());
        onPlan();
      },
      child: Padding(
        // The pill is lower than a finger.
        padding: const EdgeInsets.fromLTRB(8, 5, 20, 5),
        child: DecoratedBox(
          decoration: const ShapeDecoration(
            color: HorizonColors.control,
            shape: StadiumBorder(),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  context.l10n.seriesPlan,
                  style: MyListRowLine.style.copyWith(
                    fontWeight: FontWeight.w700,
                    color: HorizonColors.accent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
