import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_flights.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_part_heading.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_opening.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_row.dart';
import 'package:flutter/material.dart';

/// The series of the list and which of them are open.
mixin MyListSeries<T extends StatefulWidget> on MyListFlights<T> {
  /// Null never joins the titles of a series.
  SeriesGroupsViewModel? get seriesGroups;

  /// The series whose titles are open.
  final Set<int> _open = {};

  /// Of the series in the grid.
  final Map<int, SeriesLink> _links = {};

  @override
  void dispose() {
    for (final link in _links.values) {
      link.dispose();
    }
    super.dispose();
  }

  void closeSeries() => _open.clear();

  /// What shows the series [entry] stands for, when it does.
  MyListSeriesPieces? seriesFor(MediaListEntry entry) {
    final series = seriesGroups;
    final group = series?.cardGroupOf(entry);
    if (series == null || group == null) return null;
    final layout = viewModel.viewMode;
    final isOpen = _open.contains(group.id);
    void toggle(bool isOpen) =>
        setState(() => isOpen ? _open.add(group.id) : _open.remove(group.id));
    void plan(Media media) => unawaited(attempt(series.planned.add(media)));
    void undoPlan(int id) => unawaited(attempt(series.planned.undo(id)));

    if (layout.hasCards) {
      return (
        row: MyListSeriesRow(
          group: group,
          planned: series.planned,
          isOpen: isOpen,
          layout: layout,
          onToggle: toggle,
          onOpenSeries: (row) => unawaited(AppRoutes.series(row, group)),
          onEdit: edit,
          onOpenDetails: (media) => AppRoutes.mediaDetail(context, media),
          onPlan: plan,
          onUndoPlan: undoPlan,
        ),
        below: null,
      );
    }
    final link = _links[group.id] ??= SeriesLink(isOpen: isOpen);
    return (
      row: MyListSeriesCell(
        group: group,
        link: link,
        isOpen: isOpen,
        onToggle: toggle,
      ),
      below: MyListSeriesOpening(
        key: ValueKey(('open', group.id)),
        group: group,
        planned: series.planned,
        link: link,
        isOpen: isOpen,
        layout: layout,
        heading: MyListPartHeading(
          label: group.title.userPreferred,
          isFirst: true,
          onTap: () => _openPage(link, group),
        ),
        onEdit: edit,
        onOpenDetails: (media) => AppRoutes.mediaDetail(context, media),
        onPlan: plan,
        onUndoPlan: undoPlan,
      ),
    );
  }

  /// The page opens out of the series' cover.
  void _openPage(SeriesLink link, SeriesGroup group) => unawaited(
    AppRoutes.series(link.slices.first.currentContext ?? context, group),
  );
}
