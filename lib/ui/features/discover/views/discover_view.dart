import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/recommendation_anchor.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_row.dart';
import 'package:anix/ui/core/tabs/tab_search_actions.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/search_filter_sheet.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_active_filters.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_media_grid.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_poster_row.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_search_panel.dart';
import 'package:anix/ui/features/discover/views/widgets/explore_hero.dart';
import 'package:anix/ui/features/discover/views/widgets/explore_page.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';

class DiscoverView extends StatefulWidget {
  const DiscoverView({
    super.key,
    required this.viewModel,
    required this.myListViewModel,
    required this.profileViewModel,
  });

  final DiscoverViewModel viewModel;

  /// Where "Because you liked …" starts from, and what it leaves out.
  final MyListViewModel myListViewModel;

  /// The viewer's score format, to tell which scores mean "liked".
  final ProfileViewModel profileViewModel;

  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<DiscoverView> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;
  bool _isSearchOpen = false;

  /// Keeps the search field as it moves between two layouts.
  final _toolsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChanged);
    widget.viewModel.addListener(_openAskedSearch);
    widget.myListViewModel.addListener(_syncLikedAnchor);
    widget.profileViewModel.addListener(_syncLikedAnchor);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncLikedAnchor();
      _openAskedSearch();
    });
  }

  void _openAskedSearch() {
    final text = widget.viewModel.takeAskedSearch();
    if (text == null || text.isEmpty) return;
    _debounce?.cancel();
    _isSearchOpen = true;
    _searchFor(text);
  }

  /// Today's "Because you liked …" title, and the day and score format it was
  /// picked for.
  Media? _anchor;
  Object? _anchorFor;

  /// Picks the title once the user's anime list is loaded, a manga when no
  /// anime stands out. It stays for the day, while it is on the list: another
  /// score would change whose turn it is.
  void _syncLikedAnchor() {
    final list = widget.myListViewModel;
    if (!list.hasLoadedType(MediaType.anime)) return;
    final now = DateTime.now();
    final scoreFormat = widget.profileViewModel.profile?.scoreFormat;
    final pickedFor = (now.year, now.month, now.day, scoreFormat);
    final kept = _anchor;
    if (kept == null ||
        pickedFor != _anchorFor ||
        list.findEntry(kept.id) == null) {
      _anchorFor = pickedFor;
      _anchor = null;
      for (final type in MediaType.values) {
        if (!list.hasLoadedType(type)) continue;
        _anchor ??= pickRecommendationAnchor(
          list.entriesFor(type),
          now,
          scoreFormat: scoreFormat,
        );
      }
    }
    // Asked for each time: a failed read is tried again after a while.
    unawaited(widget.viewModel.loadBecauseYouLiked(_anchor));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.viewModel.removeListener(_openAskedSearch);
    widget.myListViewModel.removeListener(_syncLikedAnchor);
    widget.profileViewModel.removeListener(_syncLikedAnchor);
    _searchFocus
      ..removeListener(_onSearchFocusChanged)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// While the field has focus, Explore shows the search panel;
  /// losing it runs the search for what is typed.
  void _onSearchFocusChanged() {
    final vm = widget.viewModel;
    if (_searchFocus.hasFocus) {
      unawaited(vm.loadRecentSearches());
      final text = _searchController.text.trim();
      if (text.isNotEmpty && vm.suggestionQuery != text) {
        unawaited(vm.fetchSuggestions(text));
      }
    } else {
      _debounce?.cancel();
      _commitSearch(_searchController.text);
    }
    setState(() {});
  }

  /// Suggestions follow the typing; the full search waits for a submit.
  void _onSearchChanged(String text) {
    _debounce?.cancel();
    // Long enough to fire once per word, not once per letter.
    _debounce = Timer(const Duration(milliseconds: 650), () {
      if (!mounted) return;
      unawaited(widget.viewModel.fetchSuggestions(text));
    });
  }

  void _openSearch() {
    setState(() => _isSearchOpen = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() {
    _debounce?.cancel();
    _searchController.clear();
    final vm = widget.viewModel..cancelSuggestions();
    if (vm.filter.isSearch) {
      unawaited(vm.updateFilter(const DiscoverFilter()));
    }
    _searchFocus.unfocus();
    setState(() => _isSearchOpen = false);
  }

  void _commitSearch(String text) {
    final vm = widget.viewModel;
    if (text.trim().isNotEmpty) {
      unawaited(vm.submitSearch(text));
      return;
    }
    vm.cancelSuggestions();
    if (vm.filter.search.isNotEmpty) {
      unawaited(vm.updateFilter(vm.filter.copyWith(search: '')));
    }
  }

  /// Fills the field with [text] and runs its search.
  void _searchFor(String text) {
    _searchController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    if (_searchFocus.hasFocus) {
      _searchFocus.unfocus();
    } else {
      _commitSearch(text);
    }
  }

  void _openFromPanel(Media media) {
    _searchFocus.unfocus();
    _openDetails(media);
  }

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openCharacter(UserCharacterFavourite character) {
    _searchFocus.unfocus();
    AppRoutes.character(context, character);
  }

  void _seeAll(DiscoverBrowseKind kind, List<Media> shown) {
    AppRoutes.discoverBrowse(
      context,
      kind: kind,
      type: null,
      initialItems: shown,
    );
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SearchFilterSheet(
        initialFilter: widget.viewModel.filter,
        loadTags: widget.viewModel.loadTags,
        onApply: (newFilter) => widget.viewModel.updateFilter(newFilter),
      ),
    );
  }

  void _openCalendar() {
    AppRoutes.airingCalendar(context);
  }

  /// What the top shows: the season's most popular anime, else what is
  /// trending.
  bool _showsSeason(DiscoverViewModel vm) => vm.seasonal.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final isSearchMode = vm.filter.isSearch;
        final showsPanel =
            _searchFocus.hasFocus || (_isSearchOpen && !isSearchMode);
        final isQuiet = showsPanel || isSearchMode;

        final calendar = HeaderIconButton(
          icon: const Icon(AppIcons.calendar),
          tooltip: context.l10n.calendar,
          onPressed: _openCalendar,
        );
        final actions = TabSearchActions(
          leading: calendar,
          isOpen: isQuiet,
          tooltip: context.l10n.searchTitlesHint,
          onOpen: _openSearch,
          onClose: _closeSearch,
        );
        final tools = SearchRow(
          key: _toolsKey,
          controller: _searchController,
          focusNode: _searchFocus,
          hintText: context.l10n.searchTitlesHint,
          onChanged: _onSearchChanged,
          onSubmitted: (_) => _searchFocus.unfocus(),
          onTapOutside: _searchFocus.unfocus,
          onClear: () {
            _debounce?.cancel();
            vm.cancelSuggestions();
            // While typing, the panel goes back to recent and trending.
            if (!_searchFocus.hasFocus) _commitSearch('');
          },
          filterCount: vm.filter.pickCount,
          onFilters: _openFilters,
        );

        if (!isQuiet && vm.trending.isNotEmpty) {
          return ExplorePage(
            viewModel: vm,
            isSeason: _showsSeason(vm),
            actions: actions,
            banners: [if (vm.showcaseError != null) _showcaseError(vm)],
            rows: _rows(vm),
            onOpenDetails: _openDetails,
            onSeeAll: _seeAll,
          );
        }

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: SafeArea(
            child: Column(
              children: [
                AppTabHeader(
                  title: context.l10n.exploreTitle,
                  trailing: actions,
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: tools,
                ),
                if (DiscoverActiveFilters.isNeeded(vm.filter))
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: DiscoverActiveFilters(
                      filter: vm.filter,
                      onChanged: (filter) => unawaited(vm.updateFilter(filter)),
                    ),
                  )
                else
                  const SizedBox(height: 10),
                Expanded(
                  child: showsPanel
                      ? ValueListenableBuilder<TextEditingValue>(
                          valueListenable: _searchController,
                          builder: (context, value, _) => DiscoverSearchPanel(
                            viewModel: vm,
                            text: value.text,
                            onSearch: _searchFor,
                            onOpenMedia: _openFromPanel,
                            onOpenCharacter: _openCharacter,
                          ),
                        )
                      : isSearchMode
                      ? _buildSearchResults(vm)
                      : _placeholder(vm),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// While there are no titles yet.
  Widget _placeholder(DiscoverViewModel vm) {
    if (vm.showcaseError != null) {
      return ErrorEmptyState(
        pose: SuriPose.forError(vm.showcaseError!),
        title: context.l10n.couldNotLoad,
        message: context.l10n.errorText(vm.showcaseError!),
        actionLabel: context.l10n.tryAgain,
        onAction: () => vm.loadShowcase(force: true),
      );
    }
    // Before it loads too: that waits for the tab to be in its place.
    return const DiscoverShowcaseSkeleton();
  }

  Widget _showcaseError(DiscoverViewModel vm) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: InlineErrorBanner(
      error: vm.showcaseError!,
      showsSaved: true,
      onRetry: () => vm.loadShowcase(force: true),
    ),
  );

  /// The rows of covers below the top.
  List<Widget> _rows(DiscoverViewModel vm) {
    final l10n = context.l10n;
    final season = vm.currentSeason.label(l10n);
    final isSeason = _showsSeason(vm);
    // The rows leave out what the top already shows.
    final trending = isSeason
        ? vm.trending
        : vm.trending.skip(ExploreHero.count).toList();
    final seasonal = isSeason
        ? vm.seasonal.skip(ExploreHero.count).toList()
        : const <Media>[];
    final liked = vm.likedAnchor;
    final becauseYouLiked = [
      for (final media in vm.becauseYouLiked)
        if (widget.myListViewModel.findEntry(media.id) == null) media,
    ].take(15).toList();
    final rows = [
      (l10n.trendingNow, trending, DiscoverBrowseKind.trending),
      (
        l10n.seasonTitle(season, vm.currentYear),
        seasonal,
        DiscoverBrowseKind.season,
      ),
      if (liked != null)
        (
          l10n.becauseYouLiked(liked.title.userPreferred),
          becauseYouLiked,
          null,
        ),
      (l10n.topRated, vm.topRated, DiscoverBrowseKind.topRated),
    ].where((row) => row.$2.isNotEmpty);
    return [
      for (final (i, (title, items, kind)) in rows.indexed)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 6 : 8),
          child: DiscoverPosterRow(
            title: title,
            items: items,
            onTapMedia: _openDetails,
            onSeeAll: kind == null
                ? null
                : () => _seeAll(kind, switch (kind) {
                    DiscoverBrowseKind.trending => vm.trending,
                    DiscoverBrowseKind.season => vm.seasonal,
                    _ => vm.topRated,
                  }),
          ),
        ),
    ];
  }

  Widget _buildSearchResults(DiscoverViewModel vm) {
    return DiscoverMediaGrid(
      items: vm.searchResults,
      isLoading: vm.isSearching,
      error: vm.searchError,
      hasNextPage: vm.hasNextSearchPage,
      errorTitle: context.l10n.searchError,
      onRefresh: () => vm.runSearch(forceRefresh: true),
      onLoadMore: () => unawaited(vm.runSearch(resetPage: false)),
      onAutoLoadMore: () =>
          unawaited(vm.runSearch(resetPage: false, auto: true)),
      onTapMedia: _openDetails,
      onLongPressMedia: (media) => AppRoutes.quickEdit(context, media),
      listStatusOf: (media) =>
          widget.myListViewModel.findEntry(media.id)?.status,
    );
  }
}
