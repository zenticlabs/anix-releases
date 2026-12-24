import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_grid_card.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_tracking_card.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_caught_up_section.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sections.dart';
import 'package:flutter/material.dart';

/// The list's [sections] in the chosen [viewMode], as a sliver, with an
/// optional [discoverPrompt] after them (list mode only, as the titles of the
/// sections). The first cards stagger in when the list first appears or
/// its layout changes.
class MyListEntriesBody extends StatefulWidget {
  const MyListEntriesBody({
    super.key,
    required this.sections,
    required this.viewMode,
    required this.isAllView,
    required this.discoverPrompt,
    required this.onEdit,
    required this.onOpenDetails,
    required this.onQuickPlusOne,
    required this.onStart,
    required this.undoFor,
    this.seriesCardFor,
  });

  final List<MyListSection> sections;
  final ListViewMode viewMode;
  final bool isAllView;
  final Widget? discoverPrompt;
  final ValueChanged<MediaListEntry> onEdit;
  final ValueChanged<MediaListEntry> onOpenDetails;
  final ValueChanged<MediaListEntry> onQuickPlusOne;
  final ValueChanged<MediaListEntry> onStart;

  /// The undo action for an entry's last +1, or null when there is none.
  final VoidCallback? Function(MediaListEntry entry) undoFor;

  /// The card of the series [entry] stands for, if any (list mode only).
  final Widget? Function(MediaListEntry entry)? seriesCardFor;

  @override
  State<MyListEntriesBody> createState() => _MyListEntriesBodyState();
}

class _MyListEntriesBodyState extends State<MyListEntriesBody> {
  static const _padding = EdgeInsets.fromLTRB(16, 4, 16, 28);

  late DateTime _startedAt = DateTime.now();

  @override
  void didUpdateWidget(MyListEntriesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.viewMode != widget.viewMode ||
        (oldWidget.sections.every((s) => s.entries.isEmpty) &&
            widget.sections.any((s) => s.entries.isNotEmpty))) {
      _startedAt = DateTime.now();
    }
  }

  Widget _enter(int index, Widget child) => StaggeredEntrance(
    key: child.key,
    index: index,
    startedAt: _startedAt,
    child: child,
  );

  Widget _list({
    required double gap,
    required Widget Function(MediaListEntry entry) cardFor,
  }) {
    final prompt = widget.discoverPrompt;
    // Each row with the gap above it.
    final rows = <(double, Widget Function())>[];
    for (final section in widget.sections) {
      final title = section.title;
      if (title != null && section.byAiringDay) {
        rows.add((
          rows.isEmpty ? 4 : 20,
          () => MyListCaughtUpSection(
            key: const ValueKey('caught_up'),
            title: title,
            entries: section.entries,
            onEdit: widget.onEdit,
            onOpenDetails: widget.onOpenDetails,
          ),
        ));
        continue;
      }
      if (title != null) {
        rows.add((rows.isEmpty ? 4 : 20, () => _SectionTitle(title)));
      }
      for (final (i, entry) in section.entries.indexed) {
        final isFirst = i == 0 && (title != null || rows.isEmpty);
        rows.add((isFirst ? 0 : gap, () => cardFor(entry)));
      }
    }
    final cards = SliverList.builder(
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final (space, build) = rows[index];
        final row = _enter(index, build());
        return Padding(
          key: row.key,
          padding: EdgeInsets.only(top: space),
          child: row,
        );
      },
    );
    final slivers = [
      SliverPadding(
        padding: _padding.copyWith(bottom: prompt == null ? null : 0),
        sliver: cards,
      ),
      if (prompt != null) ...[
        SliverPadding(
          padding: _padding.copyWith(top: 16),
          sliver: SliverToBoxAdapter(child: prompt),
        ),
      ],
    ];
    return SliverMainAxisGroup(slivers: slivers);
  }

  @override
  Widget build(BuildContext context) {
    final entries = [for (final section in widget.sections) ...section.entries];
    switch (widget.viewMode) {
      case ListViewMode.list:
        return _list(
          gap: 12,
          cardFor: (entry) =>
              widget.seriesCardFor?.call(entry) ??
              EntryTrackingCard(
                key: ValueKey(entry.id),
                entry: entry,
                showListStatusBadge: widget.isAllView,
                onTap: () => widget.onEdit(entry),
                onCoverTap: () => widget.onOpenDetails(entry),
                onEdit: () => widget.onEdit(entry),
                onQuickPlusOne: () => widget.onQuickPlusOne(entry),
                onStart: () => widget.onStart(entry),
                onUndoPlusOne: widget.undoFor(entry),
              ),
        );
      case ListViewMode.grid:
        Widget card(BuildContext context, int index) {
          final entry = entries[index];
          return _enter(
            index,
            EntryGridCard(
              key: ValueKey('grid_${entry.id}'),
              entry: entry,
              onTap: () => widget.onOpenDetails(entry),
              onLongPress: () => widget.onEdit(entry),
            ),
          );
        }
        return SliverPadding(
          padding: _padding,
          sliver: SliverGrid.builder(
            gridDelegate: EntryGridCard.gridDelegate(context),
            itemCount: entries.length,
            itemBuilder: card,
          ),
        );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: AppTheme.sectionTitleStyle),
  );
}
