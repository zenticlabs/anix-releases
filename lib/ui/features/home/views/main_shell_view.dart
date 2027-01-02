import 'dart:async';

import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_page.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_blend.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/manga_accent_scope.dart';
import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/discover_view.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/views/social_view.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/home/views/widgets/main_nav_bar.dart';
import 'package:anix/ui/features/home/views/widgets/nav_bar_rise.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/my_list_view.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/profile_view.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:anix/ui/features/welcome/views/welcome_layer.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// The signed-in/guest home: four tabs in a `TabBlend`, each loaded
/// lazily. Its ViewModels come from `SessionScope`.
class MainShellView extends StatefulWidget {
  const MainShellView({super.key});

  @override
  State<MainShellView> createState() => _MainShellViewState();
}

class _MainShellViewState extends State<MainShellView> {
  int _currentIndex = 0;

  /// What the tab that opened still has to load.
  Timer? _loading;

  /// One per tab, to bring it back to its top.
  final _scrollControllers = List.generate(4, (_) => ScrollController());
  final _profileKey = GlobalKey<ProfileViewState>();

  /// Its tab, tapped again at the top, opens its search.
  final _myListKey = GlobalKey<MyListViewState>();

  late AppNavStyle _navStyle;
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
  late final WelcomeViewModel _welcome;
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
    _navStyle = _authViewModel.session.navStyle;
    _myListViewModel = context.read<MyListViewModel>();
    _seriesGroups = context.read<SeriesGroupsViewModel>();
    _discoverViewModel = context.read<DiscoverViewModel>();
    _feedViewModel = context.read<FeedViewModel>();
    _forumViewModel = context.read<ForumHomeViewModel>();
    _aniXForumViewModel = context.read<AniXForumViewModel>();
    _profileViewModel = context.read<ProfileViewModel>();
    _notificationsViewModel = context.read<NotificationsViewModel>();
    _episodeAlertsViewModel = context.read<PhoneNotificationsViewModel>();

    _welcome = context.read<WelcomeViewModel>();
    _currentIndex = _welcome.isPending
        ? _welcomeIndex
        : (_authViewModel.session.lastTabIndex ?? _homeIndex).clamp(0, 3);

    _welcome.addListener(_onWelcomeChanged);
    _authViewModel.addListener(_onAuthChanged);
    _ensureTabDataLoaded(_currentIndex);

    _isShowingNews = _isOutOfSight = _authViewModel.takeNews();
    _appUpdateViewModel = context.read<AppUpdateViewModel?>();
    _appUpdateViewModel?.addListener(_onUpdateChanged);
    _lifecycle;
    _pairing = _aniXForumViewModel.pairingCodes.listen(_pairWithAniX);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_isShowingNews) unawaited(_showNews());
      _appUpdateViewModel?.check();
      unawaited(_forumViewModel.showSaved());
    });
  }

  /// A newer version comes up by itself once (unless put off recently).
  void _onUpdateChanged() {
    final vm = _appUpdateViewModel;
    if (vm == null || !vm.promptPending || !mounted) return;
    // One thing at a time: it comes up after the card and the news.
    if (_welcome.isPending || _isShowingNews) return;
    vm.markPrompted();
    unawaited(
      vm.updatesItself ? AppRoutes.appUpdate(context) : vm.openStoreUpdate(),
    );
  }

  bool _isShowingNews = false;

  /// Until the news are over them, the tabs would flash.
  bool _isOutOfSight = false;

  Future<void> _showNews() async {
    final news = AppRoutes.news(context);
    setState(() => _isOutOfSight = false);
    await news;
    _isShowingNews = false;
    _onUpdateChanged();
  }

  /// The tab behind the card of an account's first time here.
  int get _welcomeIndex => _welcome.isNewAccount ? 1 : 0;

  void _onWelcomeChanged() {
    if (_welcome.isPending) {
      if (_currentIndex != _welcomeIndex) _selectTab(_welcomeIndex);
    } else {
      _onUpdateChanged();
    }
    setState(() {});
  }

  /// From MyAnimeList, before anything else: the card starts over with them.
  Future<void> _importList() async {
    if (await AppRoutes.malImport(context) != true || !mounted) return;
    unawaited(_profileViewModel.loadViewer());
    await _myListViewModel.loadLists(both: true, forceRefresh: true);
  }

  void _onAuthChanged() {
    if (_authViewModel.session.navStyle != _navStyle) {
      setState(() => _navStyle = _authViewModel.session.navStyle);
    }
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
    // The card asks about them first.
    if (!_welcome.isPending) unawaited(_episodeAlertsViewModel.start());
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
      final isAtTop = _scrollControllers[index].positions.every(
        (position) => !position.hasContentDimensions || position.pixels <= 0,
      );
      if (index == 0 && isAtTop && _authViewModel.session.isAuthenticated) {
        _myListKey.currentState?.openSearch();
      } else {
        _scrollToTop(index);
      }
      return;
    }
    if (_currentIndex == 2) _feedViewModel.feedHidden();
    // Before it is seen, so that nothing moves once it is.
    if (index == 2) _forumViewModel.showNews();
    setState(() => _currentIndex = index);
    _authViewModel.setLastTabIndex(index);
    // Asking redraws the page that opens, and its answer may come halfway:
    // both would take the movement's frames.
    _loading?.cancel();
    _loading = Timer(
      AppMotion.of(context, AppMotion.tabAtRest),
      () => _ensureTabDataLoaded(index),
    );
  }

  /// From My List, with the search that found nothing there.
  void _openExplore(String? search) {
    if (search != null) {
      _discoverViewModel.askSearch(search, _myListViewModel.selectedType);
    }
    _selectTab(1);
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
    if (_welcome.step != null) return _welcome.back();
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
    _loading?.cancel();
    for (final controller in _scrollControllers) {
      controller.dispose();
    }
    _appUpdateViewModel?.removeListener(_onUpdateChanged);
    _lifecycle.dispose();
    unawaited(_pairing.cancel());
    _welcome.removeListener(_onWelcomeChanged);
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
            key: _myListKey,
            viewModel: _myListViewModel,
            moves: context.read(),
            moments: context.read(),
            authViewModel: _authViewModel,
            onOpenExplore: _openExplore,
            seriesGroups: _seriesGroups,
            profileViewModel: _profileViewModel,
            arrives: () => _welcome.bringsList,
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
    if (_isOutOfSight) return const ColoredBox(color: AppTheme.amoledBlack);
    return PopScope(
      canPop: _welcome.step == null
          ? _currentIndex == _homeIndex
          : _welcome.isFirst,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        backgroundColor: AppTheme.amoledBlack,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SectionBlend(
              section: _welcome.pickedLayout,
              child: TabBlend(index: _currentIndex, children: _tabs),
            ),
            WelcomeLayer(
              viewModel: _welcome,
              navStyle: _navStyle,
              onImport: _importList,
            ),
          ],
        ),
        extendBody: _navStyle == AppNavStyle.floating,
        bottomNavigationBar: NavBarRise(
          style: _navStyle,
          child: ListenableBuilder(
            listenable: _notificationsViewModel,
            builder: (context, _) {
              final l10n = context.l10n;
              final unread = _notificationsViewModel.unreadCount;
              return AbsorbPointer(
                absorbing: _welcome.step != null,
                child: MainNavBar(
                  style: _navStyle,
                  index: _currentIndex,
                  onSelected: _selectTab,
                  names: [
                    l10n.navList,
                    l10n.navExplore,
                    l10n.navFeed,
                    l10n.navProfile,
                  ],
                  unread: switch (unread) {
                    0 => null,
                    > 99 => '99+',
                    _ => '$unread',
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
