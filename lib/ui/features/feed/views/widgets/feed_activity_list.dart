import 'dart:async';

import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_card.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_deck_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The feed's activities as a sliver: single cards and expandable decks of a
/// user's consecutive list updates (of one title, or of several), with likes, subscriptions and selection
/// for deleting. The first cards stagger in when the activities appear.
class FeedActivityList extends StatefulWidget {
  const FeedActivityList({
    super.key,
    required this.viewModel,
    required this.now,
    required this.selectionMode,
    required this.onOpenUser,
    required this.onOpenMedia,
    required this.onOpenReplies,
  });

  final FeedViewModel viewModel;
  final DateTime now;
  final bool selectionMode;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<Media> onOpenMedia;
  final ValueChanged<FeedActivityItem> onOpenReplies;

  @override
  State<FeedActivityList> createState() => _FeedActivityListState();
}

class _FeedActivityListState extends State<FeedActivityList> {
  final Set<String> _expandedDeckKeys = <String>{};
  late final DateTime _shownAt = DateTime.now();

  Future<void> _handleLike(FeedActivityItem item) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      await widget.viewModel.toggleLike(item);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _handleToggleSubscribe(FeedActivityItem item) async {
    unawaited(HapticFeedback.lightImpact());
    try {
      final subscribed = await widget.viewModel.toggleSubscription(item);
      if (mounted && subscribed != null) {
        showAppSnackBar(
          context,
          subscribed
              ? context.l10n.activityNotificationsOn
              : context.l10n.activityNotificationsOff,
          type: subscribed ? AppSnackBarType.success : AppSnackBarType.info,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  void _toggleSelection(FeedActivityItem item) {
    if (widget.viewModel.toggleSelection(item)) {
      HapticFeedback.mediumImpact();
    }
  }

  void _toggleDeckExpand(String groupKey) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_expandedDeckKeys.add(groupKey)) {
        _expandedDeckKeys.remove(groupKey);
      }
    });
  }

  void _toggleDeckSelection(FeedActivityDeckGroup group) {
    if (widget.viewModel.toggleDeckSelection(group)) {
      HapticFeedback.mediumImpact();
    }
  }

  Widget _buildGroup(FeedActivityDeckGroup group) {
    final vm = widget.viewModel;
    final now = widget.now;
    final inSelectionMode = widget.selectionMode;
    final isOwn = vm.isOwnActivity(group.latest);
    if (!group.isDeck) {
      final item = group.latest;
      return FeedActivityCard(
        key: ValueKey('feed_act_${item.id}'),
        item: item,
        relativeTime: formatActivityRelativeTime(
          context.l10n,
          item.createdDate,
          now,
        ),
        onTapUser: () => widget.onOpenUser(item.user.name),
        onTapMedia: widget.onOpenMedia,
        onToggleLike: () => _handleLike(item),
        onToggleSubscribe: isOwn ? null : () => _handleToggleSubscribe(item),
        onTapCard: () => widget.onOpenReplies(item),
        onTapComment: () => widget.onOpenReplies(item),
        canSelect: isOwn,
        selectionMode: inSelectionMode,
        isSelected: vm.isSelected(item.id),
        onLongPress: () => _toggleSelection(item),
      );
    }
    return FeedActivityDeckCard(
      key: ValueKey(group.groupKey),
      group: group,
      isExpanded: _expandedDeckKeys.contains(group.groupKey),
      now: now,
      onToggleExpand: () => _toggleDeckExpand(group.groupKey),
      onTapUser: () => widget.onOpenUser(group.user.name),
      onTapMedia: widget.onOpenMedia,
      onToggleLike: _handleLike,
      onTapCard: widget.onOpenReplies,
      onTapComment: widget.onOpenReplies,
      onLongPressRow: _toggleDeckSelection,
      onLongPressDeck: () => _toggleDeckSelection(group),
      canSelect: isOwn,
      selectionMode: inSelectionMode,
      selectedIds: vm.selectedIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.viewModel.groupedActivities;
    return SliverList.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) => StaggeredEntrance(
        index: index,
        startedAt: _shownAt,
        child: _buildGroup(groups[index]),
      ),
    );
  }
}
