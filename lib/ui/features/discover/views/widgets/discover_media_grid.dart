import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// A paged grid of covers (search results, a row's "See all"), with its
/// loading, error and empty states. Nearing the end loads the next page by
/// itself ([onAutoLoadMore]); "Load more" stays as the fallback.
class DiscoverMediaGrid extends StatelessWidget {
  const DiscoverMediaGrid({
    super.key,
    required this.items,
    required this.isLoading,
    required this.error,
    required this.hasNextPage,
    required this.errorTitle,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onAutoLoadMore,
    required this.onTapMedia,
    this.onLongPressMedia,
    this.listStatusOf,
  });

  /// How close to the end (in pixels) scrolling asks for the next page.
  static const double autoLoadExtent = 900;

  final List<Media> items;
  final bool isLoading;
  final Object? error;
  final bool hasNextPage;
  final String errorTitle;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final VoidCallback onAutoLoadMore;
  final ValueChanged<Media> onTapMedia;
  final ValueChanged<Media>? onLongPressMedia;

  /// The viewer's list status for a title, written under its cover.
  final MediaListStatus? Function(Media media)? listStatusOf;

  bool _onScroll(ScrollNotification notification) {
    if (hasNextPage &&
        !isLoading &&
        error == null &&
        notification.metrics.extentAfter < autoLoadExtent) {
      onAutoLoadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = this.error;
    if (isLoading && items.isEmpty) return const DiscoverGridSkeleton();
    if (error != null && items.isEmpty) {
      return ErrorEmptyState(
        pose: SuriPose.forError(error),
        title: errorTitle,
        message: l10n.errorText(error),
        actionLabel: l10n.tryAgain,
        onAction: onRefresh,
      );
    }
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: [
            const SizedBox(height: 90),
            ErrorEmptyState(
              pose: SuriPose.searchNoResults,
              title: l10n.noResults,
              message: l10n.noResultsHint,
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: CustomScrollView(
          slivers: [
            if (error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: InlineErrorBanner(error: error, onRetry: onRefresh),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 11,
                  childAspectRatio: 0.50,
                ),
                delegate: SliverChildBuilderDelegate((context, index) {
                  final media = items[index];
                  final status = listStatusOf?.call(media);
                  final onLongPress = onLongPressMedia;
                  return MediaPosterCard(
                    key: ValueKey('discover_grid_${media.id}'),
                    media: media,
                    // On the list, the status takes the release's place.
                    subtitle: status == null
                        ? media.posterLine(l10n)
                        : media.formatLabel(l10n),
                    listLabel: status?.labelFor(l10n, media.type),
                    onTap: () => onTapMedia(media),
                    onLongPress: onLongPress == null
                        ? null
                        : () => onLongPress(media),
                  );
                }, childCount: items.length),
              ),
            ),
            if (hasNextPage)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  child: isLoading
                      ? const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : FilledButton.tonal(
                          onPressed: onLoadMore,
                          child: Text(
                            error != null ? l10n.tryLoadMore : l10n.loadMore,
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
