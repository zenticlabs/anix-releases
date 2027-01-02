import 'dart:async';

import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/options_sheet.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_announcements_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_write_button.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_load_more_footer.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// All that AniX announced, whole and newest first. A phone that speaks for
/// it writes, corrects and deletes here.
class AniXAnnouncementsView extends StatefulWidget {
  const AniXAnnouncementsView({
    super.key,
    required this.viewModel,
    required this.forumViewModel,
  });

  final AniXAnnouncementsViewModel viewModel;
  final AniXForumViewModel forumViewModel;

  @override
  State<AniXAnnouncementsView> createState() => _AniXAnnouncementsViewState();
}

class _AniXAnnouncementsViewState extends State<AniXAnnouncementsView> {
  AniXAnnouncementsViewModel get _vm => widget.viewModel;
  bool get _isTeam => widget.forumViewModel.isTeam;

  /// The spoilers already shown, by announcement.
  final Map<int, Set<int>> _revealed = {};

  void _write([AniXAnnouncement? corrects]) =>
      unawaited(AppRoutes.announceAsAniX(context, corrects: corrects));

  Future<void> _more(AniXAnnouncement announcement) async {
    final l10n = context.l10n;
    final deletes = await showOptionsSheet<bool>(
      context,
      options: [
        (
          value: false,
          icon: AppIcons.edit,
          label: l10n.aniXAnnounceCorrect,
          hint: l10n.aniXAnnounceCorrectNote,
        ),
        (
          value: true,
          icon: AppIcons.delete,
          label: l10n.delete,
          hint: l10n.aniXDeleteAnnouncement,
        ),
      ],
    );
    if (deletes == null || !mounted) return;
    if (!deletes) return _write(announcement);
    final confirmed = await showAniXNotice(
      context,
      title: l10n.aniXDeleteQuestion,
      message: l10n.aniXDeleteAnnouncement,
      actionLabel: l10n.delete,
      canCancel: true,
    );
    if (!confirmed) return;
    try {
      await _vm.delete(announcement);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.amoledBlack,
    appBar: AppBar(
      backgroundColor: AppTheme.amoledBlack,
      title: Text(
        context.l10n.aniXAnnouncements,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => RefreshIndicator(
        onRefresh: () => _vm.load(forceRefresh: true),
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 600) {
              unawaited(_vm.loadMore(auto: true));
            }
            return false;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: _slivers(context),
          ),
        ),
      ),
    ),
  );

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    final items = _vm.items;
    final error = _vm.error;
    if (items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: error != null
              ? ErrorEmptyState(
                  pose: SuriPose.forError(error),
                  title: l10n.aniXAnnouncementsError,
                  message: l10n.errorText(error),
                  actionLabel: l10n.tryAgain,
                  onAction: _vm.load,
                )
              : _vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ErrorEmptyState(
                  pose: SuriPose.searchNoResults,
                  title: l10n.aniXAnnouncementsEmpty,
                  message: l10n.aniXAnnouncementsEmptyMessage,
                  actionLabel: _isTeam ? l10n.aniXAnnounce : null,
                  actionIcon: AppIcons.edit,
                  onAction: _isTeam ? _write : null,
                ),
        ),
      ];
    }
    return [
      if (_isTeam)
        SliverToBoxAdapter(
          child: AniXWriteLine(
            text: l10n.aniXAnnounceAsk,
            label: l10n.aniXAnnounce,
            onWrite: _write,
          ),
        ),
      SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          indent: 16,
          endIndent: 16,
          color: AppTheme.borderSubtle,
        ),
        itemBuilder: (context, index) => _item(context, items[index]),
      ),
      if (_vm.hasNextPage)
        SliverToBoxAdapter(
          child: FeedLoadMoreFooter(
            isLoadingMore: _vm.isLoading,
            error: l10n.errorTextOrNull(error),
            onLoadMore: _vm.loadMore,
          ),
        ),
      SliverPadding(
        padding: EdgeInsets.only(
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
        ),
      ),
    ];
  }

  Widget _item(BuildContext context, AniXAnnouncement announcement) {
    final l10n = context.l10n;
    final said = announcement.textIn(
      Localizations.localeOf(context).languageCode,
    );
    return Padding(
      key: ValueKey(announcement.id),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      said.title,
                      style: AppTheme.tabTitleStyle.copyWith(height: 1.3),
                    ),
                    Text(
                      forumDate(l10n, announcement.createdAt),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isTeam)
                IconButton(
                  onPressed: () => _more(announcement),
                  icon: const Icon(AppIcons.more),
                  tooltip: l10n.aniXMoreOptions,
                ),
            ],
          ),
          const SizedBox(height: 10),
          for (final block in said.blocks)
            ReviewBlockView(
              block: block,
              isFirst: block == said.blocks.first,
              isLast: block == said.blocks.last,
              fontSize: 15,
              revealed: _revealed[announcement.id] ?? const {},
              onReveal: (spoiler) => setState(
                () => (_revealed[announcement.id] ??= {}).add(spoiler),
              ),
              onOpenUrl: (url) => unawaited(LinkRoutes.open(context, url)),
            ),
        ],
      ),
    );
  }
}
