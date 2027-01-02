import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/list_parts_keeper.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_follow.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_grid.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_part_heading.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_opening.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_year_heading.dart';
import 'package:flutter/material.dart';

/// The titles of the open list, one under the other, the first one larger. In
/// a [MyListFollow].
class MyListRows extends StatelessWidget {
  const MyListRows({
    super.key,
    required this.entries,
    required this.viewModel,
    required this.moves,
    required this.banners,
    this.parts,
    this.seriesFor,
    required this.onEdit,
    required this.onOpenDetails,
    required this.onStep,
    required this.onStart,
    required this.onUndo,
  });

  final List<MediaListEntry> entries;
  final MyListViewModel viewModel;
  final ListMoves moves;

  /// Over the titles: the line about the list and the offer to complete some.
  final List<Widget> banners;

  /// The same [entries] split by status, in All.
  final List<ListPart>? parts;

  /// The row of the series an entry stands for, when it does.
  final MyListSeriesPieces? Function(MediaListEntry entry)? seriesFor;
  final void Function(MediaListEntry entry, MyListSpots spots) onEdit;
  final ValueChanged<MediaListEntry> onOpenDetails;
  final void Function(MediaListEntry entry, MyListSpots spots) onStep;
  final void Function(MediaListEntry entry, MyListSpots spots) onStart;
  final ValueChanged<MediaListEntry> onUndo;

  /// The lists one goes on from open with a larger title.
  bool get _hasLarge =>
      viewModel.viewMode != ListViewMode.compact &&
      viewModel.customList == null &&
      viewModel.filterQuery.isEmpty &&
      !viewModel.hasActiveFilters &&
      switch (viewModel.selectedStatus) {
        MediaListStatus.current ||
        MediaListStatus.repeating ||
        MediaListStatus.planning ||
        MediaListStatus.paused => true,
        _ => false,
      };

  /// Its count is of titles: a series is one row but several of them.
  Widget _partHeading(
    BuildContext context,
    ListPart part, {
    required bool isFirst,
  }) => MyListPartHeading(
    label: part.status.labelFor(context.l10n, viewModel.selectedType),
    count: viewModel.matchingEntries
        .where((entry) => moves.partOf(entry) == part.status)
        .length,
    isFirst: isFirst,
    onTap: () => viewModel.setSelectedStatus(part.status),
  );

  @override
  Widget build(BuildContext context) {
    // Its place is the next one's as soon as it closes.
    final large = _hasLarge
        ? entries
              .where(
                (entry) =>
                    moves.moveOf(entry.mediaId)?.stage != ListMoveStage.closing,
              )
              .firstOrNull
              ?.mediaId
        : null;
    final isPlanning = viewModel.selectedStatus == MediaListStatus.planning;
    final pick = isPlanning ? viewModel.firstPlanned?.mediaId : null;
    final layout = viewModel.viewMode;
    final isGrid = layout == ListViewMode.grid;
    // One that was large closes over the one that is now.
    final grid = large == null
        ? 0
        : entries.indexWhere((entry) => entry.mediaId == large) + 1;
    final items = <MyListItem>[];
    void line(Key key, ValueGetter<Widget> child) =>
        items.add((key: key, child: child, isCell: false, below: null));
    int? year;
    final openings = <int, ListPart>{
      for (final part in parts ?? const <ListPart>[])
        part.entries.first.mediaId: part,
    };
    for (final (i, entry) in entries.indexed) {
      if (openings[entry.mediaId] case final part?) {
        line(
          ValueKey(part.status),
          () => _partHeading(context, part, isFirst: i == 0),
        );
      }
      final ended = entry.completedAt.year;
      if (viewModel.isByYear && (i == 0 || ended != year)) {
        year = ended;
        line(
          // By its first title too: titles held in place may repeat a year.
          ValueKey((ended, entry.mediaId)),
          () => MyListYearHeading(ended, isFirst: i == 0),
        );
      }
      final id = entry.mediaId;
      if (seriesFor?.call(entry) case final series?) {
        items.add((
          key: ValueKey(id),
          child: () => series.row,
          isCell: isGrid,
          below: series.below,
        ));
        continue;
      }
      items.add((
        key: ValueKey(id),
        isCell: isGrid && i >= grid,
        below: null,
        child: () => MyListRow(
          entry: moves.shown(entry),
          layout: isGrid && i < grid ? ListViewMode.list : layout,
          move: moves.moveOf(id),
          isLarge: id == large,
          isBestPick: id == large && id == pick && entry.media.isReleased,
          canUndo: moves.canUndo(id),
          onTap: (spots) => onEdit(entry, spots),
          onOpenDetails: () => onOpenDetails(entry),
          onStep: (spots) => onStep(entry, spots),
          onStart: (spots) => onStart(entry, spots),
          onUndo: () => onUndo(entry),
        ),
      ));
    }
    if (isGrid) return MyListGrid(banners: banners, items: items);
    final first = banners.length;
    // By what the keys hold: a key's own hash costs ten times that of an id.
    final places = {
      for (final (i, item) in items.indexed)
        if (item.key case ValueKey<Object>(:final value)) value: first + i,
    };
    return ListView.custom(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      childrenDelegate: SliverChildBuilderDelegate(
        (context, index) => index < first
            ? banners[index]
            : MyListFollow.row(
                key: items[index - first].key,
                child: items[index - first].child(),
              ),
        childCount: first + items.length,
        // A title that leaves takes nothing from the ones under it.
        findChildIndexCallback: (key) =>
            key is ValueKey<Object> ? places[key.value] : null,
      ),
    );
  }
}
