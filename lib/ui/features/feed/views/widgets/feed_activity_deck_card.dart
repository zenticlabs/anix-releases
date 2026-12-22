import 'dart:math' as math;

import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_deck_activity_row.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_deck_header.dart';
import 'package:flutter/material.dart';

/// A user's consecutive list updates, of one title or of several in a row, as
/// a stacked deck. The
/// summary header stays put; opening unfolds the activities from under it as
/// compact rows inside the same card.
class FeedActivityDeckCard extends StatefulWidget {
  const FeedActivityDeckCard({
    super.key,
    required this.group,
    required this.isExpanded,
    required this.now,
    required this.onToggleExpand,
    this.onTapUser,
    required this.onTapMedia,
    required this.onToggleLike,
    required this.onTapCard,
    required this.onTapComment,
    this.onLongPressRow,
    this.onLongPressDeck,
    this.selectedIds = const <int>{},
    this.selectionMode = false,
    this.canSelect = false,
  });

  /// Opened decks this long also get a "Collapse" button after the last row.
  static const int bottomCollapseMin = 8;

  final FeedActivityDeckGroup group;
  final bool isExpanded;
  final DateTime now;
  final VoidCallback onToggleExpand;
  final VoidCallback? onTapUser;
  final ValueChanged<Media> onTapMedia;
  final ValueChanged<FeedActivityItem> onToggleLike;
  final ValueChanged<FeedActivityItem> onTapCard;
  final ValueChanged<FeedActivityItem> onTapComment;
  final ValueChanged<FeedActivityDeckGroup>? onLongPressRow;
  final VoidCallback? onLongPressDeck;
  final Set<int> selectedIds;
  final bool selectionMode;
  final bool canSelect;

  @override
  State<FeedActivityDeckCard> createState() => _FeedActivityDeckCardState();
}

class _FeedActivityDeckCardState extends State<FeedActivityDeckCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
    reverseDuration: const Duration(milliseconds: 200),
    value: widget.isExpanded ? 1 : 0,
  )..addStatusListener(_onStatus);

  late final CurvedAnimation _expansion = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  @override
  void didUpdateWidget(FeedActivityDeckCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded == oldWidget.isExpanded) return;
    if (widget.isExpanded) {
      _controller.forward();
    } else {
      _controller.reverse();
      _keepHeaderInView();
    }
  }

  @override
  void dispose() {
    _expansion.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onStatus(AnimationStatus status) {
    // Drops the opened activities from the tree once fully closed.
    if (status == AnimationStatus.dismissed && mounted) setState(() {});
  }

  /// Collapsing from far down the deck would leave the feed scrolled past it:
  /// bring the deck's top back into view while it closes.
  void _keepHeaderInView() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
    });
  }

  /// Staggered reveal of the [index]th opened activity (capped so long decks
  /// don't drag).
  Animation<double> _itemAnimation(int index) {
    final start = math.min(index * 0.07, 0.3);
    final end = math.min(start + 0.62, 1.0);
    return _controller.drive(
      CurveTween(curve: Interval(start, end, curve: Curves.easeOutCubic)),
    );
  }

  Widget _reveal(int index, Widget child, {required double slideFrom}) {
    final animation = _itemAnimation(index);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: Offset(0, slideFrom),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  String _timeOf(FeedActivityItem item) =>
      formatActivityRelativeTime(context.l10n, item.createdDate, widget.now);

  @override
  Widget build(BuildContext context) {
    final media = widget.group.media;
    if (media == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final group = widget.group;
    final selectedCount = group.items
        .where((item) => widget.selectedIds.contains(item.id))
        .length;
    final hasSelection = selectedCount > 0;
    final selecting = widget.selectionMode && widget.canSelect;
    final showOpened = widget.isExpanded || !_controller.isDismissed;

    final header = FeedDeckHeader(
      group: group,
      media: media,
      now: widget.now,
      expansion: _expansion,
      isExpanded: widget.isExpanded,
      onTap: selecting
          ? (widget.onLongPressDeck ?? () {})
          : widget.onToggleExpand,
      onToggleExpand: widget.onToggleExpand,
      onLongPress: widget.canSelect ? widget.onLongPressDeck : null,
      onTapUser: widget.onTapUser,
      onTapMedia: widget.onTapMedia,
      selectionMode: widget.selectionMode,
      canSelect: widget.canSelect,
      selectedCount: selectedCount,
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: hasSelection ? scheme.primary : AppTheme.borderSubtle,
        width: hasSelection ? 1.5 : 1,
      ),
    );
    final cardColor = hasSelection
        ? Color.alphaBlend(
            scheme.primary.withValues(alpha: 0.10),
            AppTheme.surfaceBase,
          )
        : AppTheme.surfaceBase;

    final deck = Material(
      color: cardColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (showOpened)
            SizeTransition(
              sizeFactor: _expansion,
              alignment: Alignment.topCenter,
              child: _buildRows(),
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _StackedEdges(
        expansion: _expansion,
        layers: group.count >= 3 ? 2 : 1,
        child: deck,
      ),
    );
  }

  Widget _buildRows() {
    final isMultiTitle = widget.group.isMultiTitle;
    final rows = isMultiTitle
        ? widget.group.titles
        : [
            for (final item in widget.group.items)
              FeedActivityDeckGroup(items: [item]),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1, thickness: 1, color: AppTheme.borderSubtle),
        const SizedBox(height: 4),
        for (final (i, row) in rows.indexed)
          _reveal(
            i,
            FeedDeckActivityRow(
              key: ValueKey('feed_deck_row_${row.latest.id}'),
              group: row,
              showMedia: isMultiTitle,
              relativeTime: _timeOf(row.latest),
              onTap: () => widget.onTapCard(row.latest),
              onTapMedia: () {
                final media = row.media;
                if (media != null) widget.onTapMedia(media);
              },
              onTapComment: () => widget.onTapComment(row.latest),
              onToggleLike: () => widget.onToggleLike(row.latest),
              onLongPress: widget.onLongPressRow != null
                  ? () => widget.onLongPressRow!(row)
                  : null,
              selectionMode: widget.selectionMode,
              canSelect: widget.canSelect,
              isSelected: row.items.every(
                (item) => widget.selectedIds.contains(item.id),
              ),
            ),
            slideFrom: -0.35,
          ),
        if (rows.length >= FeedActivityDeckCard.bottomCollapseMin)
          _CollapseButton(onTap: widget.onToggleExpand)
        else
          const SizedBox(height: 4),
      ],
    );
  }
}

/// The edges of the cards "behind" a closed deck; they slide away as it opens.
class _StackedEdges extends StatelessWidget {
  const _StackedEdges({
    required this.expansion,
    required this.layers,
    required this.child,
  });

  final Animation<double> expansion;
  final int layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: expansion,
      child: child,
      builder: (context, child) {
        final closed = 1 - expansion.value;
        final inset = (layers == 2 ? 10.0 : 5.0) * closed;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            if (closed > 0 && layers == 2)
              _edge(
                inset: 16,
                bottom: 0,
                height: 22,
                radius: 14,
                color: AppTheme.amoledBlack,
                borderAlpha: 0.45,
                opacity: closed,
              ),
            if (closed > 0)
              _edge(
                inset: 8,
                bottom: layers == 2 ? 5 * closed : 0,
                height: 26,
                radius: 15,
                color: AppTheme.surfaceBase,
                borderAlpha: 0.72,
                opacity: closed,
              ),
            Padding(
              padding: EdgeInsets.only(bottom: inset),
              child: child,
            ),
          ],
        );
      },
    );
  }

  Widget _edge({
    required double inset,
    required double bottom,
    required double height,
    required double radius,
    required Color color,
    required double borderAlpha,
    required double opacity,
  }) {
    return Positioned(
      left: inset,
      right: inset,
      bottom: bottom,
      height: height,
      child: Opacity(
        opacity: opacity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: AppTheme.borderSubtle.withValues(alpha: borderAlpha),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollapseButton extends StatelessWidget {
  const _CollapseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.l10n.collapse,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  AppIcons.chevronUp,
                  size: 15,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
