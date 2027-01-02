import 'dart:async';

import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/l10n/recency_period.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/suri_list_end.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/views/widgets/notification_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key, required this.viewModel});

  final NotificationsViewModel viewModel;

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  int? _loadingActivityId;

  /// When the current list appeared, for their staggered entrance:
  /// reset when the first page of a category arrives.
  DateTime _shownAt = DateTime.now();
  bool _hadItems = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadNotifications(force: true, markAsRead: true);
    });
  }

  void _openPreferences() {
    AppRoutes.notificationSettings(context);
  }

  Future<void> _markAllRead() async {
    unawaited(HapticFeedback.selectionClick());
    try {
      await widget.viewModel.markAllAsRead();
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.allNotificationsRead,
          type: AppSnackBarType.success,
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

  void _openMedia(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    AppRoutes.userProfile(context, username);
  }

  Future<void> _handleNotificationTap(AppNotification item) async {
    final activityId = item.activityId;
    if (activityId != null && activityId > 0) {
      if (_loadingActivityId != null) return;
      setState(() => _loadingActivityId = activityId);
      try {
        final fetched = await widget.viewModel.fetchActivity(activityId);
        if (!mounted) return;
        if (fetched != null) {
          await AppRoutes.activityReplies(
            context,
            item: fetched,
            onSelectUser: _openUserProfile,
            onSelectMedia: _openMedia,
          );
          return;
        }
        if (item.user != null) {
          _openUserProfile(item.user!.name);
        }
      } catch (e) {
        if (mounted) {
          showAppSnackBar(
            context,
            context.l10n.errorText(e),
            type: AppSnackBarType.error,
          );
        }
      } finally {
        if (mounted) {
          setState(() => _loadingActivityId = null);
        }
      }
      return;
    }

    final threadId = item.threadId;
    if (threadId != null && threadId > 0) {
      await AppRoutes.forumThread(
        context,
        ForumThread.linked(threadId),
        commentId: item.commentId,
      );
      return;
    }

    final media = item.media;
    if (media != null) {
      _openMedia(media);
      return;
    }
    final user = item.user;
    if (user != null) {
      _openUserProfile(user.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          context.l10n.notifications,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        actions: [
          ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              final hasUnread =
                  widget.viewModel.unreadCount > 0 ||
                  widget.viewModel.items.any((n) => n.isUnread);
              return IconButton(
                onPressed: hasUnread ? _markAllRead : null,
                icon: const Icon(AppIcons.checkAll),
                tooltip: context.l10n.markAllRead,
              );
            },
          ),
          IconButton(
            onPressed: _openPreferences,
            icon: const Icon(AppIcons.filters),
            tooltip: context.l10n.notificationPreferences,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final now = DateTime.now();
          final hasItems = vm.items.isNotEmpty;
          if (hasItems && !_hadItems) _shownAt = now;
          _hadItems = hasItems;

          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: UnderlineTabs(
                    tabs: [
                      for (final c in AniListNotificationCategory.values)
                        UnderlineTab(c.label(context.l10n)),
                    ],
                    selectedIndex: vm.selectedCategory.index,
                    onSelect: (index) => vm.setCategory(
                      AniListNotificationCategory.values[index],
                    ),
                  ),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (vm.isLoading && vm.items.isEmpty) {
                        return const RowListSkeleton();
                      }

                      if (vm.error != null && vm.items.isEmpty) {
                        return ErrorEmptyState(
                          pose: SuriPose.forError(vm.error!),
                          title: context.l10n.notificationsLoadError,
                          message: context.l10n.errorText(vm.error!),
                          actionLabel: context.l10n.tryAgain,
                          onAction: () => vm.loadNotifications(
                            force: true,
                            markAsRead: true,
                          ),
                        );
                      }

                      if (vm.items.isEmpty) {
                        return ErrorEmptyState(
                          pose: SuriPose.allCaughtUp,
                          title: context.l10n.allCaughtUp,
                          message: context.l10n.notificationsEmptyMessage,
                        );
                      }

                      final rows = _rows(vm.items, now);
                      final showFooter = vm.hasNextPage;
                      // Footer slot: "load more" while pages remain, Suri
                      // once the whole inbox is on screen.
                      return RefreshIndicator(
                        onRefresh: () =>
                            vm.loadNotifications(force: true, markAsRead: true),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                          itemCount: rows.length + 1,
                          itemBuilder: (context, index) {
                            if (index == rows.length && !showFooter) {
                              return const SuriListEnd();
                            }
                            if (index == rows.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (vm.loadMoreError != null) ...[
                                      Text(
                                        context.l10n.errorText(
                                          vm.loadMoreError!,
                                        ),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: scheme.error,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                    ],
                                    FilledButton.tonal(
                                      onPressed: vm.isLoadingMore
                                          ? null
                                          : vm.loadMore,
                                      child: vm.isLoadingMore
                                          ? const SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              vm.loadMoreError != null
                                                  ? context.l10n.tryLoadMore
                                                  : context.l10n.loadMore,
                                            ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final row = rows[index];
                            final group = row.group;
                            if (group == null) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  top: 18,
                                  bottom: 2,
                                ),
                                child: Text(
                                  row.period!.label(context.l10n).toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              );
                            }
                            return StaggeredEntrance(
                              key: ValueKey('notification_${group.latest.id}'),
                              index: index,
                              startedAt: _shownAt,
                              child: NotificationRow(
                                group: group,
                                now: now,
                                onTap: _handleNotificationTap,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A period heading ([period]) or the notifications of one row ([group]).
typedef _Row = ({RecencyPeriod? period, NotificationGroup? group});

List<_Row> _rows(List<AppNotification> items, DateTime now) {
  final rows = <_Row>[];
  RecencyPeriod? current;
  for (final group in NotificationGroup.groupEpisodes(items)) {
    final period = RecencyPeriod.of(group.latest.createdDate, now);
    if (period != current) {
      rows.add((period: period, group: null));
      current = period;
    }
    rows.add((period: null, group: group));
  }
  return rows;
}
