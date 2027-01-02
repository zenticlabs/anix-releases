import 'package:anix/domain/models/social_page.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_titles.dart';
import 'package:anix/ui/core/utils/selected_value.dart';
import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/anix_forum_home_view.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/feed_view.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_notifications_button.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_home_view.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_pills.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';

/// The Feed tab: the Feed and the forums (AniList's and AniX's own), one at a
/// time, changed by the titles on top and the pills below them.
class SocialView extends StatefulWidget {
  const SocialView({
    super.key,
    required this.viewModel,
    required this.forumViewModel,
    required this.aniXForumViewModel,
    required this.authViewModel,
    required this.profileViewModel,
    required this.notificationsViewModel,
    required this.scrollController,
    required this.onPageChanged,
  });

  final FeedViewModel viewModel;
  final ForumHomeViewModel forumViewModel;
  final AniXForumViewModel aniXForumViewModel;
  final AuthViewModel authViewModel;
  final ProfileViewModel profileViewModel;
  final NotificationsViewModel notificationsViewModel;

  /// The shell's, to bring the tab back to its top.
  final ScrollController scrollController;

  /// The other page came on screen: what it shows may have to load.
  final VoidCallback onPageChanged;

  @override
  State<SocialView> createState() => _SocialViewState();
}

class _SocialViewState extends State<SocialView> {
  /// Each page is built when first seen and then kept, with what was being
  /// written or searched there.
  final Set<SocialPage> _seen = {};

  /// What shows here of the forums: the pages listen to the rest themselves.
  late final _shown = SelectedValue(
    Listenable.merge([widget.forumViewModel, widget.aniXForumViewModel]),
    () => (
      widget.forumViewModel.page,
      widget.aniXForumViewModel.hasNews,
      widget.aniXForumViewModel.isTeam,
      widget.aniXForumViewModel.home?.waitingCount,
    ),
  );

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  void _select(SocialPage page) {
    FocusScope.of(context).unfocus();
    widget.forumViewModel.open(page);
    widget.onPageChanged();
  }

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: _shown, builder: _buildPages);

  Widget _buildPages(BuildContext context, Widget? _) {
    final l10n = context.l10n;
    final page = widget.forumViewModel.page;
    _seen.add(page);
    final titles = TabTitles(
      labels: [l10n.feedTitle, l10n.forumTitle],
      selected: widget.forumViewModel.isOpen ? 1 : 0,
      onSelect: (index) => _select(
        index == 0 ? SocialPage.feed : widget.forumViewModel.lastForum,
      ),
      news: widget.aniXForumViewModel.hasNews && page != SocialPage.aniXForum
          ? (
              index: 1,
              label: widget.aniXForumViewModel.isTeam
                  ? l10n.aniXWaitsForYou
                  : l10n.aniXNewAnswer,
            )
          : null,
    );
    final aniX = widget.aniXForumViewModel;
    final pills = ForumPills(
      page: page,
      onSelect: _select,
      waiting: aniX.home?.waitingCount ?? 0,
      onModerate: aniX.isTeam ? () => AppRoutes.aniXModeration(context) : null,
    );
    return SectionBlend(
      section: page,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_seen.contains(SocialPage.feed))
            _page(
              isShown: page == SocialPage.feed,
              child: FeedView(
                viewModel: widget.viewModel,
                authViewModel: widget.authViewModel,
                profileViewModel: widget.profileViewModel,
                scrollController: widget.scrollController,
                titles: titles,
                actions: _bell(),
              ),
            ),
          if (_seen.contains(SocialPage.aniListForum))
            _page(
              isShown: page == SocialPage.aniListForum,
              child: ForumHomeView(
                viewModel: widget.forumViewModel,
                titles: titles,
                pills: widget.aniXForumViewModel.isAvailable ? pills : null,
                actions: _bell(),
                scrollController: widget.scrollController,
                canFollow: widget.authViewModel.session.isAuthenticated,
              ),
            ),
          if (_seen.contains(SocialPage.aniXForum))
            _page(
              isShown: page == SocialPage.aniXForum,
              child: AniXForumHomeView(
                viewModel: widget.aniXForumViewModel,
                forumViewModel: widget.forumViewModel,
                titles: titles,
                pills: pills,
                actions: _bell(),
                scrollController: widget.scrollController,
              ),
            ),
        ],
      ),
    );
  }

  Widget _bell() => ListenableBuilder(
    listenable: Listenable.merge([
      widget.authViewModel,
      widget.notificationsViewModel,
    ]),
    builder: (context, _) => widget.authViewModel.session.isAuthenticated
        ? FeedNotificationsButton(
            unreadCount: widget.notificationsViewModel.unreadCount,
            onPressed: () => AppRoutes.notifications(context),
          )
        : const SizedBox.shrink(),
  );

  Widget _page({required bool isShown, required Widget child}) => Offstage(
    key: ValueKey(child.runtimeType),
    offstage: !isShown,
    child: TickerMode(
      enabled: isShown,
      child: HeroMode(enabled: isShown, child: child),
    ),
  );
}
