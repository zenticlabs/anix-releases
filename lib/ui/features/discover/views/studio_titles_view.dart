import 'dart:async';

import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/header_icon_button.dart';
import 'package:anix/ui/features/discover/view_models/studio_titles_view_model.dart';
import 'package:anix/ui/features/discover/views/widgets/discover_media_grid.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// What a studio or producer worked on. AniList has no search nor filters
/// for it, only an order.
class StudioTitlesView extends StatelessWidget {
  const StudioTitlesView({
    super.key,
    required this.viewModel,
    required this.myListViewModel,
  });

  final StudioTitlesViewModel viewModel;

  /// Whose statuses are written under the covers.
  final MyListViewModel myListViewModel;

  Future<void> _pickSort(BuildContext context) async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet<StudioSort>(
      context,
      title: l10n.sortBy,
      value: viewModel.sort,
      options: [
        for (final sort in StudioSort.values)
          (
            value: sort,
            label: switch (sort) {
              StudioSort.popularity => l10n.sortPopularity,
              StudioSort.score => l10n.sortTopScore,
              StudioSort.newest => l10n.sortNewest,
            },
          ),
      ],
    );
    if (picked != null) await viewModel.setSort(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        titleSpacing: 0,
        title: Text(
          viewModel.studio.name,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 8, right: 12),
            child: HeaderIconButton(
              icon: const Icon(AppIcons.sort),
              tooltip: l10n.sortBy,
              onPressed: () => _pickSort(context),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          // The list too: statuses under the covers follow its edits.
          listenable: Listenable.merge([viewModel, myListViewModel]),
          builder: (context, _) => DiscoverMediaGrid(
            key: ValueKey(viewModel.sort),
            items: viewModel.items,
            isLoading: viewModel.isLoading,
            error: viewModel.error,
            hasNextPage: viewModel.hasNextPage,
            errorTitle: l10n.couldNotLoad,
            onRefresh: () => viewModel.load(forceRefresh: true),
            onLoadMore: () => unawaited(viewModel.loadMore()),
            onAutoLoadMore: () => unawaited(viewModel.loadMore(auto: true)),
            onTapMedia: (media) => AppRoutes.mediaDetail(context, media),
            onLongPressMedia: (media) => AppRoutes.quickEdit(context, media),
            listStatusOf: (media) =>
                myListViewModel.findEntry(media.id)?.status,
          ),
        ),
      ),
    );
  }
}
