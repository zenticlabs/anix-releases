import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:anix/ui/core/widgets/manga_accent_scope.dart';
import 'package:anix/ui/core/widgets/switch_fade.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/views/search_filter_sheet.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_media_grid.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Every title of one Explore row ("See all"), genre or tag, searchable and filterable.
/// One season steps to the next with the header arrows or a sideways swipe.
class DiscoverBrowseView extends StatefulWidget {
  const DiscoverBrowseView({
    super.key,
    required this.viewModel,
    required this.myListViewModel,
  });

  /// Owned by `AppRoutes.discoverBrowse`, not disposed here.
  final DiscoverBrowseViewModel viewModel;

  /// Whose statuses are written under the covers.
  final MyListViewModel myListViewModel;

  @override
  State<DiscoverBrowseView> createState() => _DiscoverBrowseViewState();
}

class _DiscoverBrowseViewState extends State<DiscoverBrowseView> {
  final _searchController = TextEditingController();

  /// A swipe faster than this (px/s) changes the season.
  static const double _swipeVelocity = 350;

  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _title(DiscoverBrowseViewModel vm) {
    final l10n = context.l10n;
    final season = vm.filter.season;
    final years = vm.filter.years;
    final oneSeason = vm.isOneSeason && season != null && years != null
        ? '${season.label(l10n)} ${years.from}'
        : null;
    if (vm.kind case DiscoverBrowseKind.genre || DiscoverBrowseKind.tag) {
      // What is picked now, which the filters may have changed.
      final picked = vm.pickedThemes;
      return [
        if (picked.length > 2)
          // All of them would be cut in the middle of a word.
          '${picked.first} +${picked.length - 1}'
        else if (picked.isNotEmpty)
          picked.join(', ')
        else
          vm.type == MediaType.anime ? l10n.anime : l10n.manga,
        ?oneSeason,
      ].join(' • ');
    }
    if (oneSeason != null) return oneSeason;
    return switch (vm.kind) {
      DiscoverBrowseKind.trending => l10n.trendingNow,
      DiscoverBrowseKind.topRated => l10n.topRated,
      DiscoverBrowseKind.season => l10n.season,
      _ => vm.name,
    };
  }

  void _step(int step) {
    unawaited(HapticFeedback.selectionClick());
    widget.viewModel.stepSeason(step);
  }

  void _onSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < _swipeVelocity) return;
    // A swipe to the left shows what comes next, like turning a page.
    _step(velocity < 0 ? 1 : -1);
  }

  void _openFilters() {
    final vm = widget.viewModel;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SearchFilterSheet(
        initialFilter: vm.filter,
        resetFilter: vm.initialFilter,
        loadTags: vm.loadTags,
        onApply: vm.applyFilter,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final l10n = context.l10n;
    return MangaAccentScope(
      isManga: vm.type == MediaType.manga,
      child: ListenableBuilder(
        // The list too: statuses under the covers follow its edits.
        listenable: Listenable.merge([vm, widget.myListViewModel]),
        builder: (context, _) => Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            titleSpacing: 0,
            title: Text(
              _title(vm),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              if (vm.isOneSeason) ...[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.previousSeason,
                  icon: const Icon(AppIcons.chevronLeft),
                  onPressed: () => _step(-1),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: l10n.nextSeason,
                  icon: const Icon(AppIcons.chevronRight),
                  onPressed: () => _step(1),
                ),
              ],
              Padding(
                padding: const EdgeInsets.only(left: 2, right: 12),
                child: HeaderIconButton(
                  icon: const Icon(AppIcons.filters),
                  tooltip: l10n.filters,
                  onPressed: _openFilters,
                  showDot: vm.hasChangedFilters,
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  child: TextField(
                    controller: _searchController,
                    onChanged: vm.setSearch,
                    onSubmitted: (_) => unawaited(vm.load()),
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchThisList,
                      prefixIcon: const Icon(AppIcons.search, size: 20),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, value, _) => value.text.isEmpty
                            ? const SizedBox.shrink()
                            : IconButton(
                                tooltip: l10n.clearSearch,
                                icon: const Icon(AppIcons.close, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  vm.setSearch('');
                                },
                              ),
                      ),
                      isDense: true,
                    ),
                  ),
                ),
                SizedBox(
                  height: 2,
                  child: vm.isLoading && vm.items.isNotEmpty
                      ? const LinearProgressIndicator(minHeight: 2)
                      : null,
                ),
                Expanded(
                  child: GestureDetector(
                    onHorizontalDragEnd: vm.isOneSeason ? _onSwipe : null,
                    child: SwitchFade(
                      value: vm.itemsVersion,
                      builder: (context, opacity) => FadeTransition(
                        opacity: opacity,
                        child: DiscoverMediaGrid(
                          // A new search starts at the top.
                          key: ValueKey(vm.itemsVersion),
                          items: vm.items,
                          isLoading: vm.isLoading,
                          error: vm.error,
                          hasNextPage: vm.hasNextPage,
                          errorTitle: l10n.couldNotLoad,
                          onRefresh: () => vm.load(forceRefresh: true),
                          onLoadMore: () => unawaited(vm.loadMore()),
                          onAutoLoadMore: () =>
                              unawaited(vm.loadMore(auto: true)),
                          onTapMedia: (media) =>
                              AppRoutes.mediaDetail(context, media),
                          onLongPressMedia: (media) =>
                              AppRoutes.quickEdit(context, media),
                          listStatusOf: (media) => widget.myListViewModel
                              .findEntry(media.id)
                              ?.status,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
