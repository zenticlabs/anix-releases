import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/nav_icon_hop.dart';
import 'package:anix/ui/core/tabs/tab_slide.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/manga_accent_scope.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_view.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/social_view.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The signed-in/guest home: four tabs in a `TabSlide`, each loaded
/// lazily. Its ViewModels come from `SessionScope`.
class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _currentIndex = 0;

  /// One per tab, to bring it back to its top.
  final _scrollControllers = List.generate(4, (_) => ScrollController());
  final _profileKey = GlobalKey<ProfileViewState>();

  late final AuthViewModel _authViewModel;
  late final MyListViewModel _myListViewModel;
  late final SeriesGroupsViewModel _seriesGroups;
  late final DiscoverViewModel _discoverViewModel;
  late final FeedViewModel _feedViewModel;
  late final ForumHomeViewModel _forumViewModel;
  late final AniXForumViewModel _aniXForumViewModel;
  late final ProfileViewModel _profileViewModel;
  late final NotificationsViewModel _notificationsViewModel;
  late final PhoneNotificationsViewModel _episodeAlertsViewModel;
  AppUpdateViewModel? _appUpdateViewModel;

  /// Coming back to the app looks for a newer version (throttled).
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => _appUpdateViewModel?.check(),
  );

  Object? _lastShownAuthError;
  late final StreamSubscription<String> _pairing;

  @override
  void initState() {
    super.initState();
    _authViewModel = context.read<AuthViewModel>();
    _myListViewModel = context.read<MyListViewModel>();
    _seriesGroups = context.read<SeriesGroupsViewModel>();
    _discoverViewModel = context.read<DiscoverViewModel>();
    _feedViewModel = context.read<FeedViewModel>();
    _forumViewModel = context.read<ForumHomeViewModel>();
    _aniXForumViewModel = context.read<AniXForumViewModel>();
    _profileViewModel = context.read<ProfileViewModel>();
    _notificationsViewModel = context.read<NotificationsViewModel>();
    _episodeAlertsViewModel = context.read<PhoneNotificationsViewModel>();

    _currentIndex = (_authViewModel.session.lastTabIndex ?? _homeIndex).clamp(
      0,
      3,
    );

    _authViewModel.addListener(_onAuthChanged);
    _ensureTabDataLoaded(_currentIndex);

    _appUpdateViewModel = context.read<AppUpdateViewModel?>();
    _appUpdateViewModel?.addListener(_onUpdateChanged);
    _lifecycle;
    _pairing = _aniXForumViewModel.pairingCodes.listen(_pairWithAniX);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _appUpdateViewModel?.check(),
    );
  }

  /// A newer version comes up by itself once (unless put off recently).
  void _onUpdateChanged() {
    final vm = _appUpdateViewModel;
    if (vm == null || !vm.promptPending || !mounted) return;
    vm.markPrompted();
    unawaited(AppRoutes.appUpdate(context));
  }

  void _onAuthChanged() {
    if (!_authViewModel.session.isAuthenticated) {
      unawaited(_episodeAlertsViewModel.signedOut());
    }
    if (!_authViewModel.session.isAuthenticated &&
        (_notificationsViewModel.unreadCount > 0 ||
            _notificationsViewModel.items.isNotEmpty)) {
      _notificationsViewModel.clear();
    }
    final err = _authViewModel.error;
    if (err != null && err != _lastShownAuthError && mounted) {
      _lastShownAuthError = err;
      showAppSnackBar(
        context,
        context.l10n.errorText(err),
        type: AppSnackBarType.error,
      );
    } else if (err == null) {
      _lastShownAuthError = null;
    }
  }

  void _ensureTabDataLoaded(int index) {
    final session = _authViewModel.session;
    if (index == 1) {
      _discoverViewModel.loadShowcase();
    } else if (index == 2) {
      unawaited(_showSocial());
    }
    if (!session.isAuthenticated) return;
    unawaited(_episodeAlertsViewModel.start());
    if (!_myListViewModel.hasLoaded && !_myListViewModel.isLoading) {
      _myListViewModel.loadLists(both: true);
    }
    // The full profile (4 rate-limit points) waits for its tab.
    if (index != 3) unawaited(_profileViewModel.loadViewer());
    _notificationsViewModel.refreshUnreadCount();
    if (index == 3) _profileViewModel.loadProfile();
  }

  /// Loads the page the Feed tab is on: the Feed, or a forum, which guests
  /// read too.
  Future<void> _showSocial() async {
    await _forumViewModel.restore(
      hasAniXForum: _aniXForumViewModel.isAvailable,
    );
    if (!mounted || _currentIndex != 2) return;
    if (_forumViewModel.page != SocialPage.aniXForum) {
      unawaited(_aniXForumViewModel.checkNews());
    }
    if (_forumViewModel.isOpen) {
      _feedViewModel.feedHidden();
      if (_forumViewModel.page == SocialPage.aniXForum) {
        unawaited(_aniXForumViewModel.refreshIfStale());
      }
      // AniX's page has the picture and the faces of AniList's forum too.
      await _forumViewModel.refreshIfStale();
    } else if (_authViewModel.session.isAuthenticated) {
      unawaited(_feedViewModel.loadFeed());
      _feedViewModel.feedShown();
      await _feedViewModel.refreshLatestIfStale();
    }
  }

  void _selectTab(int index) {
    if (_currentIndex == index) {
      _scrollToTop(index);
      return;
    }
    if (_currentIndex == 2) _feedViewModel.feedHidden();
    setState(() => _currentIndex = index);
    _authViewModel.setLastTabIndex(index);
    _ensureTabDataLoaded(index);
  }

  /// From another screen, such as Settings.
  void _openAniXForum() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    _forumViewModel.open(SocialPage.aniXForum);
    _currentIndex == 2 ? unawaited(_showSocial()) : _selectTab(2);
  }

  /// The QR that makes this phone speak for AniX in its own forum was opened.
  Future<void> _pairWithAniX(String code) async {
    final l10n = context.l10n;
    if (!_aniXForumViewModel.isSignedIn) {
      showAppSnackBar(context, l10n.aniXSignIn);
      return;
    }
    try {
      await _aniXForumViewModel.pair(code);
      await _aniXForumViewModel.load();
      if (!mounted) return;
      _openAniXForum();
      showAppSnackBar(context, l10n.aniXPaired, type: AppSnackBarType.success);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.errorText(e), type: AppSnackBarType.error);
    }
  }

  static const Duration _toTop = Duration(milliseconds: 320);

  /// Scrolls the tab's content to its start. From far down it jumps near it
  /// first, so a long list isn't built all the way up.
  void _scrollToTop(int index) {
    final still = MediaQuery.disableAnimationsOf(context);
    for (final position in _scrollControllers[index].positions.toList()) {
      if (!position.hasContentDimensions || position.pixels <= 0) continue;
      final near = position.viewportDimension * 2;
      if (still || position.pixels > near) position.jumpTo(still ? 0 : near);
      if (still) continue;
      unawaited(
        position.animateTo(0, duration: _toTop, curve: Curves.easeOutCubic),
      );
    }
  }

  /// Back goes to the first tab before leaving the app. The tab on screen
  /// may be picking activities: its own `PopScope` ends that instead.
  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    final isSelecting = switch (_currentIndex) {
      2 => _feedViewModel.hasSelection,
      3 => _profileKey.currentState?.isSelecting ?? false,
      _ => false,
    };
    if (!isSelecting) _selectTab(_homeIndex);
  }

  /// The tab a new session opens on.
  int get _homeIndex {
    final session = _authViewModel.session;
    return session.isGuest && !session.isAuthenticated ? 1 : 0;
  }

  @override
  void dispose() {
    for (final controller in _scrollControllers) {
      controller.dispose();
    }
    _appUpdateViewModel?.removeListener(_onUpdateChanged);
    _lifecycle.dispose();
    unawaited(_pairing.cancel());
    _authViewModel.removeListener(_onAuthChanged);
    super.dispose();
  }

  /// Made once: with new widgets, every change of tabs rebuilt the four pages
  /// whole, hidden ones too, in its first frame.
  late final List<Widget> _tabs = _buildTabs();

  List<Widget> _buildTabs() {
    final pages = [
      RepaintBoundary(
        child: ListenableBuilder(
          listenable: _myListViewModel,
          builder: (context, child) => MangaAccentScope(
            isManga: _myListViewModel.selectedType == MediaType.manga,
            child: child!,
          ),
          child: MyListView(
            viewModel: _myListViewModel,
            authViewModel: _authViewModel,
            seriesGroups: _seriesGroups,
            profileViewModel: _profileViewModel,
            onOpenExplore: () => _selectTab(1),
          ),
        ),
      ),
      RepaintBoundary(
        child: ListenableBuilder(
          listenable: _discoverViewModel,
          builder: (context, child) => MangaAccentScope(
            isManga: _discoverViewModel.filter.type == MediaType.manga,
            child: child!,
          ),
          child: DiscoverView(
            viewModel: _discoverViewModel,
            myListViewModel: _myListViewModel,
            profileViewModel: _profileViewModel,
          ),
        ),
      ),
      RepaintBoundary(
        child: SocialView(
          viewModel: _feedViewModel,
          forumViewModel: _forumViewModel,
          aniXForumViewModel: _aniXForumViewModel,
          onPageChanged: () => unawaited(_showSocial()),
          authViewModel: _authViewModel,
          profileViewModel: _profileViewModel,
          notificationsViewModel: _notificationsViewModel,
          scrollController: _scrollControllers[2],
        ),
      ),
      RepaintBoundary(
        child: ProfileView(
          key: _profileKey,
          onOpenAniXForum: _aniXForumViewModel.isAvailable
              ? _openAniXForum
              : null,
          scrollController: _scrollControllers[3],
          viewModel: _profileViewModel,
          authViewModel: _authViewModel,
          myListViewModel: _myListViewModel,
        ),
      ),
    ];

    return [
      for (final (index, page) in pages.indexed)
        // Lists without a controller of their own take this one.
        PrimaryScrollController(
          controller: _scrollControllers[index],
          child: page,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: _currentIndex == _homeIndex,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        backgroundColor: AppTheme.amoledBlack,
        body: TabSlide(index: _currentIndex, children: _tabs),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
          ),
          child: ListenableBuilder(
            listenable: _notificationsViewModel,
            builder: (context, _) {
              final unread = _notificationsViewModel.unreadCount;
              final unreadLabel = unread > 99 ? '99+' : '$unread';
              return NavigationBar(
                selectedIndex: _currentIndex,
                onDestinationSelected: _selectTab,
                // The icon's hop is the answer to the finger.
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                destinations: [
                  NavigationDestination(
                    icon: _hopping(0, const Icon(AppIcons.navListOutline)),
                    selectedIcon: _hopping(0, const Icon(AppIcons.navList)),
                    label: context.l10n.navList,
                  ),
                  NavigationDestination(
                    icon: _hopping(1, const Icon(AppIcons.navExploreOutline)),
                    selectedIcon: _hopping(1, const Icon(AppIcons.navExplore)),
                    label: context.l10n.navExplore,
                  ),
                  NavigationDestination(
                    icon: _hopping(
                      2,
                      Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: scheme.primary,
                        textColor: scheme.onPrimary,
                        label: Text(unreadLabel),
                        child: const Icon(AppIcons.navFeedOutline),
                      ),
                    ),
                    selectedIcon: _hopping(
                      2,
                      Badge(
                        isLabelVisible: unread > 0,
                        backgroundColor: scheme.primary,
                        textColor: scheme.onPrimary,
                        label: Text(unreadLabel),
                        child: const Icon(AppIcons.navFeed),
                      ),
                    ),
                    label: context.l10n.navFeed,
                  ),
                  NavigationDestination(
                    icon: _hopping(3, const Icon(AppIcons.person)),
                    selectedIcon: _hopping(
                      3,
                      const Icon(AppIcons.personFilled),
                    ),
                    label: context.l10n.navProfile,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _hopping(int index, Widget icon) =>
      NavIconHop(isSelected: _currentIndex == index, child: icon);
}
