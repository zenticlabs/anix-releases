import 'package:anix/domain/models/media.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_thread_card.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/episode_threads_row.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_card.dart';
import 'package:flutter/material.dart';

/// What people make of the title: the best liked reviews and the discussions
/// on the forum, those of the episodes in a row of their own.
class MediaDetailSocial extends StatelessWidget {
  const MediaDetailSocial({super.key, required this.viewModel});

  final MediaDetailViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final media = viewModel.media;
    final reviews = viewModel.reviews;
    final episodes = viewModel.episodeThreads;
    final others = viewModel.otherThreads;
    final threadsError = viewModel.threadsError;
    final hasThreads =
        episodes.isNotEmpty || others.isNotEmpty || threadsError != null;

    Widget inset(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (reviews.isNotEmpty) ...[
          inset(
            MediaDetailSectionHeader(
              title: l10n.reviews,
              isFirst: true,
              onOpen: media.hasMoreReviews
                  ? () => AppRoutes.reviews(context, media)
                  : null,
            ),
          ),
          for (final review in reviews)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                mediaDetailInset,
                0,
                mediaDetailInset,
                10,
              ),
              child: ReviewCard(
                review: review,
                onTap: () => AppRoutes.review(context, review, media),
              ),
            ),
        ],
        if (hasThreads) ...[
          inset(
            MediaDetailSectionHeader(
              title: l10n.discussions,
              isFirst: reviews.isEmpty,
              onOpen: viewModel.hasMoreThreads
                  ? () => AppRoutes.forumThreads(context, media)
                  : null,
            ),
          ),
          if (threadsError != null)
            inset(
              InlineErrorBanner(
                error: threadsError,
                onRetry: viewModel.loadThreads,
              ),
            ),
          if (episodes.isNotEmpty)
            EpisodeThreadsRow(
              threads: episodes,
              isAnime: media.type == MediaType.anime,
              onOpen: (thread) => AppRoutes.forumThread(context, thread),
            ),
          for (final (index, thread) in others.indexed)
            Padding(
              padding: EdgeInsets.fromLTRB(
                mediaDetailInset,
                index == 0 && episodes.isEmpty ? 0 : 10,
                mediaDetailInset,
                0,
              ),
              child: ForumThreadCard(
                thread: thread,
                onTap: () => AppRoutes.forumThread(context, thread),
              ),
            ),
        ] else if (viewModel.isLoadingThreads)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (reviews.isEmpty)
          ErrorEmptyState(
            pose: SuriPose.searchNoResults,
            title: l10n.reviewsEmptyTitle,
            message: l10n.reviewsEmptyMessage,
          ),
      ],
    );
  }
}
