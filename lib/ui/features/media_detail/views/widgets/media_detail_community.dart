import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_following_section.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_reviews.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_threads.dart';
import 'package:flutter/material.dart';

/// What people make of the title: friends who have it, the reviews
/// and the discussions on the forum.
class MediaDetailCommunity extends StatelessWidget {
  const MediaDetailCommunity({
    super.key,
    required this.media,
    required this.following,
    required this.reviews,
    required this.accent,
    required this.onOpenUser,
    required this.onOpenReview,
    required this.onSeeAllReviews,
    this.threads = const [],
    this.isLoadingThreads = false,
    this.threadsError,
    required this.onOpenThread,
    required this.onRetryThreads,
    this.onSeeAllThreads,
  });

  final Media media;
  final List<FollowingMediaEntry> following;
  final List<MediaReview> reviews;
  final Color accent;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<MediaReview> onOpenReview;
  final VoidCallback onSeeAllReviews;
  final List<ForumThread> threads;
  final bool isLoadingThreads;
  final Object? threadsError;
  final ValueChanged<ForumThread> onOpenThread;
  final VoidCallback onRetryThreads;

  /// Null when [threads] are all there are.
  final VoidCallback? onSeeAllThreads;

  @override
  Widget build(BuildContext context) {
    final hasThreads = threads.isNotEmpty || threadsError != null;
    final isFirst = following.isEmpty && reviews.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (following.isNotEmpty)
          MediaDetailFollowingSection(
            media: media,
            entries: following,
            accent: accent,
            onOpenUser: onOpenUser,
          ),
        if (reviews.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
            child: MediaDetailReviews(
              reviews: reviews,
              topGap: following.isEmpty ? 12 : 24,
              onOpenReview: onOpenReview,
              onSeeAll: media.hasMoreReviews ? onSeeAllReviews : null,
            ),
          ),
        if (hasThreads)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: mediaDetailInset),
            child: MediaDetailThreads(
              threads: threads,
              error: threadsError,
              topGap: isFirst ? 12 : 24,
              onOpen: onOpenThread,
              onRetry: onRetryThreads,
              onSeeAll: onSeeAllThreads,
            ),
          )
        else if (isLoadingThreads)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (isFirst)
          ErrorEmptyState(
            pose: SuriPose.searchNoResults,
            title: context.l10n.reviewsEmptyTitle,
            message: context.l10n.reviewsEmptyMessage,
          ),
      ],
    );
  }
}
