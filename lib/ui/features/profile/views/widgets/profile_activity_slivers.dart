import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/l10n/recency_period.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_compact_activity_tile.dart';
import 'package:flutter/material.dart';

/// The profile's Activity tab as slivers: filter chips, the selection bar
/// for deleting own activities, the list and its load-more footer.
List<Widget> buildProfileActivitySlivers({
  required BuildContext context,
  required List<FeedActivityItem> activities,
  required bool hasNextPage,
  required FeedFilter selectedFilter,
  required bool isLoadingFilter,
  required bool isLoadingMore,
  required bool isOwnProfile,
  required ValueChanged<FeedFilter> onSelectFilter,
  required VoidCallback onLoadMore,
  required ValueChanged<Media> onTapMedia,
  required ValueChanged<FeedActivityItem> onToggleLike,
  required ValueChanged<FeedActivityItem> onTapCard,
  required ValueChanged<FeedActivityItem> onTapComment,
  Set<int> selectedIds = const {},
  bool isDeletingSelected = false,
  ValueChanged<FeedActivityItem>? onToggleSelect,
  VoidCallback? onCancelSelection,
  VoidCallback? onDeleteSelected,
  String? activityError,
}) {
  final now = DateTime.now();
  final rows = _activityRows(activities, now);
  final selectionMode = isOwnProfile && selectedIds.isNotEmpty;
  return [
    SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (selectionMode)
              Builder(
                builder: (context) {
                  final scheme = Theme.of(context).colorScheme;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: isDeletingSelected
                              ? null
                              : onCancelSelection,
                          icon: const Icon(AppIcons.close, size: 18),
                          tooltip: context.l10n.cancelSelection,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            selectedIds.length == 1
                                ? context.l10n.oneSelected
                                : context.l10n.selectedCount(
                                    selectedIds.length,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: isDeletingSelected
                              ? null
                              : onDeleteSelected,
                          icon: isDeletingSelected
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  AppIcons.delete,
                                  size: 16,
                                  color: scheme.error,
                                ),
                          label: Text(
                            context.l10n.delete,
                            style: TextStyle(
                              color: scheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            Stack(
              children: [
                UnderlineTabs(
                  tabs: [
                    for (final f in FeedFilter.values)
                      UnderlineTab(f.label(context.l10n)),
                  ],
                  selectedIndex: FeedFilter.values.indexOf(selectedFilter),
                  onSelect: (i) => onSelectFilter(FeedFilter.values[i]),
                ),
                if (isLoadingFilter)
                  const Positioned(
                    right: 0,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
              ],
            ),
            if (activityError != null) ...[
              const SizedBox(height: 10),
              Builder(
                builder: (context) {
                  final errColor = Theme.of(context).colorScheme.error;
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: errColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: errColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      activityError,
                      style: TextStyle(fontSize: 12, color: errColor),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ),
    if (activities.isEmpty)
      SliverToBoxAdapter(
        child: ErrorEmptyState(
          pose: SuriPose.searchNoResults,
          title: context.l10n.noRecentActivities,
          message: context.l10n.noPublicActivityInFilter,
        ),
      )
    else ...[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (_, index) {
            final row = rows[index];
            final group = row.group;
            if (group == null) {
              return Padding(
                padding: EdgeInsets.only(top: index == 0 ? 4 : 22, bottom: 2),
                child: Text(
                  row.period!.label(context.l10n).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: AppTheme.textMuted,
                  ),
                ),
              );
            }
            final item = group.latest;
            return ProfileCompactActivityTile(
              key: ValueKey('profile_act_${item.id}'),
              group: group,
              relativeTime: formatActivityRelativeTime(
                context.l10n,
                item.createdDate,
                now,
              ),
              onTapMedia: onTapMedia,
              onToggleLike: () => onToggleLike(item),
              onTapCard: () => onTapCard(item),
              onTapComment: () => onTapComment(item),
              canSelect: isOwnProfile,
              selectionMode: selectionMode,
              isSelected: group.items.every((i) => selectedIds.contains(i.id)),
              onLongPress: onToggleSelect != null
                  ? () {
                      // A grouped row selects (or clears) all its updates.
                      final select = !group.items.every(
                        (i) => selectedIds.contains(i.id),
                      );
                      for (final i in group.items) {
                        if (selectedIds.contains(i.id) != select) {
                          onToggleSelect(i);
                        }
                      }
                    }
                  : null,
            );
          },
        ),
      ),
      if (activityError != null && activities.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
            child: Builder(
              builder: (context) {
                final errColor = Theme.of(context).colorScheme.error;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: errColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: errColor.withValues(alpha: 0.35)),
                  ),
                  child: Text(
                    activityError,
                    style: TextStyle(fontSize: 12, color: errColor),
                  ),
                );
              },
            ),
          ),
        ),
      if (hasNextPage)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: FilledButton.tonal(
              onPressed: isLoadingMore ? null : onLoadMore,
              child: isLoadingMore
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(context.l10n.loadMore),
            ),
          ),
        ),
    ],
  ];
}

/// A period heading ([period]) or a row of grouped updates ([group]).
typedef _Row = ({RecencyPeriod? period, FeedActivityDeckGroup? group});

/// Groups consecutive updates of a title and heads each period with its name.
List<_Row> _activityRows(List<FeedActivityItem> activities, DateTime now) {
  final rows = <_Row>[];
  RecencyPeriod? current;
  for (final group in FeedActivityDeckGroup.groupConsecutive(activities)) {
    final period = RecencyPeriod.of(group.latest.createdDate, now);
    if (period != current) {
      rows.add((period: period, group: null));
      current = period;
    }
    rows.add((period: null, group: group));
  }
  return rows;
}
