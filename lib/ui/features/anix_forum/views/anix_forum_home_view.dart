import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_announcement_block.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_thread_row.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_type_tile.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_write_button.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_hero.dart';
import 'package:flutter/material.dart';

/// AniX's own forum: what people ask of the app, by type, and what moved last.
class AniXForumHomeView extends StatefulWidget {
  const AniXForumHomeView({
    super.key,
    required this.viewModel,
    required this.forumViewModel,
    required this.titles,
    required this.pills,
    required this.actions,
    required this.scrollController,
  });

  final AniXForumViewModel viewModel;

  /// AniList's forum, for the picture and faces on top.
  final ForumHomeViewModel forumViewModel;

  /// The titles of the tab's pages (`TabTitles`), and the two forums.
  final Widget titles;
  final Widget pills;
  final Widget actions;
  final ScrollController scrollController;

  @override
  State<AniXForumHomeView> createState() => _AniXForumHomeViewState();
}

class _AniXForumHomeViewState extends State<AniXForumHomeView> {
  AniXForumViewModel get viewModel => widget.viewModel;
  ForumHomeViewModel get forumViewModel => widget.forumViewModel;

  /// The page may be built under another tab or screen: what it says waits
  /// until the person is looking at it.
  bool get _isInSight =>
      TickerMode.valuesOf(context).enabled &&
      (ModalRoute.isCurrentOf(context) ?? true);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInSight) unawaited(_offerGuide());
  }

  Future<void> _offerGuide() async {
    if (!await viewModel.wantsGuide() || !mounted || !_isInSight) return;
    unawaited(viewModel.markGuideSeen());
    await AppRoutes.aniXGuide(context);
  }

  void _write(BuildContext context) =>
      unawaited(AppRoutes.writeToAniX(context));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([viewModel, forumViewModel]),
    builder: (context, _) => TabPage(
      actions: widget.actions,
      controller: widget.scrollController,
      section: viewModel.home == null,
      onRefresh: viewModel.load,
      hero: ForumHero(
        front: forumViewModel.front,
        titles: widget.titles,
        line: context.l10n.aniXForumLine,
      ),
      belowHero: widget.pills,
      slivers: _slivers(context),
    ),
  );

  List<Widget> _slivers(BuildContext context) {
    final l10n = context.l10n;
    final home = viewModel.home;
    final error = viewModel.error;
    if (home == null) {
      return [
        SliverToBoxAdapter(
          child: error == null
              ? const _HomeSkeleton()
              : ErrorEmptyState(
                  pose: SuriPose.forError(error),
                  title: l10n.forumLoadError,
                  message: l10n.errorText(error),
                  actionLabel: l10n.tryAgain,
                  onAction: viewModel.load,
                ),
        ),
      ];
    }
    if (home.isEmpty && home.mineCount == 0) {
      return [
        SliverToBoxAdapter(
          child: ErrorEmptyState(
            pose: SuriPose.searchNoResults,
            title: l10n.aniXEmptyTitle,
            message: viewModel.isTeam
                ? l10n.aniXEmptyTeam
                : l10n.aniXEmptyMessage,
            actionLabel: viewModel.isTeam ? l10n.aniXAnnounce : l10n.aniXWrite,
            actionIcon: AppIcons.edit,
            onAction: () => viewModel.isTeam
                ? unawaited(AppRoutes.announceAsAniX(context))
                : _write(context),
          ),
        ),
      ];
    }
    return [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: InlineErrorBanner(
                  error: error,
                  showsSaved: true,
                  onRetry: viewModel.load,
                ),
              ),
            const SizedBox(height: 6),
            if (viewModel.isTeam)
              AniXWriteLine(
                text: l10n.aniXAnnounceAsk,
                label: l10n.aniXAnnounce,
                onWrite: () => unawaited(AppRoutes.announceAsAniX(context)),
              )
            else
              AniXWriteLine(
                text: l10n.aniXForumAsk,
                label: l10n.aniXWrite,
                onWrite: () => _write(context),
              ),
            if (home.announcement case final announcement?)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: AniXAnnouncementBlock(
                  announcement: announcement,
                  onTap: () => AppRoutes.aniXAnnouncements(context),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: AniXTypeGrid(
                tileOf: (type, {required isWide}) {
                  final count = home.counts[type] ?? 0;
                  if (isWide && count == 0) return null;
                  return AniXTypeTile(
                    type: type,
                    label: type.pluralLabel(l10n),
                    count: count,
                    isWide: isWide,
                    onTap: () => AppRoutes.aniXThreads(context, type),
                  );
                },
              ),
            ),
            if (viewModel.isSignedIn && !viewModel.isTeam)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: _MineBlock(home: home),
              ),
            if (home.latest.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 2),
                child: Text(l10n.aniXLatest, style: AppTheme.sectionTitleStyle),
              ),
          ],
        ),
      ),
      SliverList.separated(
        itemCount: home.latest.length,
        separatorBuilder: (_, _) => const Divider(
          height: 1,
          indent: 16,
          endIndent: 16,
          color: AppTheme.borderSubtle,
        ),
        itemBuilder: (context, index) {
          final thread = home.latest[index];
          return AniXThreadRow(
            thread: thread,
            detail: thread.type.label(l10n),
            onTap: () =>
                AppRoutes.aniXThread(context, thread.id, thread: thread),
          );
        },
      ),
      const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
    ];
  }
}

/// Leads to what the viewer wrote, saying whether AniX answered.
class _MineBlock extends StatelessWidget {
  const _MineBlock({required this.home});

  final AniXForumHome home;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasNews = home.unreadCount > 0;
    return Semantics(
      button: true,
      child: SolidBlock(
        padding: EdgeInsets.zero,
        radius: 18,
        child: InkWell(
          onTap: () => AppRoutes.aniXMine(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                children: [
                  if (hasNews)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aniXMine,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          hasNews
                              ? l10n.aniXMineNews(home.unreadCount)
                              : l10n.aniXMineCount(home.mineCount),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    AppIcons.chevronRight,
                    size: 16,
                    color: AppTheme.textMuted,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The page while it loads, with its shape.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) => const SkeletonScope(
    child: Padding(
      padding: EdgeInsets.fromLTRB(16, 18, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          SkeletonBox(width: 170, height: 18, borderRadius: 6),
          SizedBox(height: 2),
          _TwoBoxes(),
          _TwoBoxes(),
          SkeletonBox(height: 58, borderRadius: 18),
          SizedBox(height: 8),
          SkeletonBox(width: 110, height: 18, borderRadius: 6),
          SkeletonBox(height: 40),
          SkeletonBox(height: 40),
        ],
      ),
    ),
  );
}

class _TwoBoxes extends StatelessWidget {
  const _TwoBoxes();

  @override
  Widget build(BuildContext context) => const Row(
    spacing: 10,
    children: [
      Expanded(child: SkeletonBox(height: 92, borderRadius: 18)),
      Expanded(child: SkeletonBox(height: 92, borderRadius: 18)),
    ],
  );
}
