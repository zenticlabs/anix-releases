import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_community_header.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_row.dart';
import 'package:flutter/material.dart';

/// The best liked reviews of a title, and the way to the others.
class MediaDetailReviews extends StatelessWidget {
  const MediaDetailReviews({
    super.key,
    required this.reviews,
    required this.topGap,
    required this.onOpenReview,
    this.onSeeAll,
  });

  final List<MediaReview> reviews;

  /// Above the title's text.
  final double topGap;
  final ValueChanged<MediaReview> onOpenReview;

  /// Null when these are all there are.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MediaDetailCommunityHeader(
          title: context.l10n.reviews,
          topGap: topGap,
          onSeeAll: onSeeAll,
        ),
        for (final (index, review) in reviews.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppTheme.borderSubtle),
          ReviewRow(review: review, onTap: () => onOpenReview(review)),
        ],
      ],
    );
  }
}
