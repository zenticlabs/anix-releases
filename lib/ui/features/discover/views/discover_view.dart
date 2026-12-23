import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/recommendation_anchor.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_type_selector.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:anix/ui/core/widgets/tab_cover_backdrop.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/search_filter_sheet.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_media_grid.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_poster_row.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_search_panel.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_spotlight.dart';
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

  /// Where the content starts: the top picture runs behind the spotlight.
  final _contentKey = GlobalKey();

  /// The spotlight's title on screen, whose picture is at the top.
  final _spotlightPage = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(_onSearchFocusChanged);
    widget.myListViewModel.addListener(_syncLikedAnchor);
    widget.profileViewModel.addListener(_syncLikedAnchor);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncLikedAnchor();
    });
  }

  /// Picks today's "Because you liked …" title for the type shown, once
  /// the user's list of that type is loaded.
  void _syncLikedAnchor() {
    final type = widget.viewModel.filter.type;
    final list = widget.myListViewModel;
    if (!list.hasLoadedType(type)) return;
    unawaited(
      widget.viewModel.loadBecauseYouLiked(
        pickRecommendationAnchor(
          list.entriesFor(type),
          DateTime.now(),
          scoreFormat: widget.profileViewModel.profile?.scoreFormat,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    widget.myListViewModel.removeListener(_syncLikedAnchor);
    widget.profileViewModel.removeListener(_syncLikedAnchor);
    _searchFocus
      ..removeListener(_onSearchFocusChanged)
      ..dispose();
    _searchController.dispose();
    _spotlightPage.dispose();
    super.dispose();
  }

  /// While the field has focus, Explore shows the search panel (and dims
  /// the backdrop); losing it runs the search for what is typed.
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
      type: widget.viewModel.filter.type,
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

  /// What the spotlight shows: the season's most popular anime, else what is
  /// trending.
  bool _spotlightsSeason(DiscoverViewModel vm) =>
      vm.filter.type == MediaType.anime && vm.seasonal.isNotEmpty;

  Widget _topPicture(DiscoverViewModel vm, {required bool quiet}) {
    final items = _spotlightsSeason(vm) ? vm.seasonal : vm.trending;
    return ValueListenableBuilder<int>(
      valueListenable: _spotlightPage,
      builder: (context, page, _) {
        final media = items.elementAtOrNull(page) ?? items.firstOrNull;
        return TopPicture(
          url: media?.bannerImage ?? media?.bestCover,
          quiet: quiet,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final isSearchMode =
            vm.filter.hasActiveFilters || vm.filter.sort != 'TRENDING_DESC';
        final isQuiet = _searchFocus.hasFocus || isSearchMode;

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: TabCoverBackdrop(
            fadeEndAnchor: _contentKey,
            anchorOverlap: isQuiet ? 64 : HighlightLockup.height,
            picture: _topPicture(vm, quiet: isQuiet),
            dimmed: isQuiet,
            child: SafeArea(
              child: Column(
                children: [
                  AppTabHeader(
                    title: context.l10n.exploreTitle,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        HeaderIconButton(
                          icon: const Icon(AppIcons.calendar),
                          tooltip: context.l10n.calendar,
                          onPressed: _openCalendar,
                        ),
                        const SizedBox(width: 8),
                        HeaderIconButton(
                          icon: const Icon(AppIcons.filters),
                          tooltip: context.l10n.filters,
                          onPressed: _openFilters,
                          showDot: vm.filter.hasActiveFilters,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            focusNode: _searchFocus,
                            onChanged: _onSearchChanged,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (_) => _searchFocus.unfocus(),
                            onTapOutside: (_) => _searchFocus.unfocus(),
                            decoration: InputDecoration(
                              hintText: vm.filter.type == MediaType.anime
                                  ? context.l10n.searchAnimeHint
                                  : context.l10n.searchMangaHint,
                              prefixIcon: const Icon(AppIcons.search, size: 20),
                              suffixIcon:
                                  ValueListenableBuilder<TextEditingValue>(
                                    valueListenable: _searchController,
                                    builder: (context, value, _) {
                                      if (value.text.isEmpty) {
                                        return const SizedBox.shrink();
                                      }
                                      return IconButton(
                                        onPressed: () {
                                          _debounce?.cancel();
                                          _searchController.clear();
                                          vm.cancelSuggestions();
                                          // While typing, the panel goes
                                          // back to recent and trending.
                                          if (!_searchFocus.hasFocus) {
                                            _commitSearch('');
                                          }
                                        },
                                        icon: const Icon(
                                          AppIcons.close,
                                          size: 18,
                                        ),
                                      );
                                    },
                                  ),
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        MediaTypeSelector(
                          selected: vm.filter.type,
                          onChanged: (type) {
                            _spotlightPage.value = 0;
                            unawaited(vm.setMediaType(type));
                            _syncLikedAnchor();
                          },
                          compact: true,
                        ),
                      ],
                    ),
                  ),
                  if (isSearchMode)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: TextButton(
                          onPressed: () {
                            _debounce?.cancel();
                            _searchController.clear();
                            vm.clearFilters();
                          },
                          child: Text(context.l10n.clearSearch),
                        ),
                      ),
                    )
                  else
                    const SizedBox(height: 10),
                  Expanded(
                    key: _contentKey,
                    child: _searchFocus.hasFocus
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
                        : SwitchFade(
                            // Placeholders fade into the titles too.
                            value: (vm.filter.type, vm.trending.isEmpty),
                            builder: (_, opacity) => FadeTransition(
                              opacity: opacity,
                              child: _buildShowcase(vm),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShowcase(DiscoverViewModel vm) {
    if (vm.isLoadingHome && vm.trending.isEmpty) {
      return const DiscoverShowcaseSkeleton();
    }
    if (vm.showcaseError != null && vm.trending.isEmpty) {
      return ErrorEmptyState(
        pose: SuriPose.forError(vm.showcaseError!),
        title: context.l10n.couldNotLoad,
        message: context.l10n.errorText(vm.showcaseError!),
        actionLabel: context.l10n.tryAgain,
        onAction: () => vm.loadShowcase(force: true),
      );
    }

    final l10n = context.l10n;
    final season = vm.currentSeason.label(l10n);
    final isSeason = _spotlightsSeason(vm);
    // The rows leave out what the spotlight already shows.
    final trending = isSeason
        ? vm.trending
        : vm.trending.skip(DiscoverSpotlight.count).toList();
    final seasonal = isSeason
        ? vm.seasonal.skip(DiscoverSpotlight.count).toList()
        : const <Media>[];
    final liked = vm.likedAnchor;
    final becauseYouLiked = [
      for (final media in vm.becauseYouLiked)
        if (widget.myListViewModel.findEntry(media.id) == null) media,
    ].take(15).toList();
    return RefreshIndicator(
      onRefresh: () => vm.loadShowcase(force: true),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          if (vm.showcaseError != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: InlineErrorBanner(
                error: vm.showcaseError!,
                showsSaved: true,
                onRetry: () => vm.loadShowcase(force: true),
              ),
            ),
          DiscoverSpotlight(
            key: ValueKey(isSeason),
            items: isSeason ? vm.seasonal : vm.trending,
            labelFor: isSeason ? l10n.seasonSpotlightRank : l10n.trendingRank,
            onTapMedia: _openDetails,
            page: _spotlightPage,
          ),
          for (final (title, items, kind) in [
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
          ])
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 22),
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
        ],
      ),
    );
  }

  Widget _buildSearchResults(DiscoverViewModel vm) {
    return DiscoverMediaGrid(
      items: vm.searchResults,
      isLoading: vm.isSearching,
      error: vm.searchError,
      hasNextPage: vm.hasNextSearchPage,
      errorTitle: context.l10n.searchError,
      onRefresh: () => vm.runSearch(),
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
