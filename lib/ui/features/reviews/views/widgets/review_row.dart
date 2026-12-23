import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_author.dart';
import 'package:flutter/material.dart';

/// A review in a list, flat on the page: who, what they gave and their
/// summary. A tap opens it.
class ReviewRow extends StatelessWidget {
  const ReviewRow({super.key, required this.review, required this.onTap});

  final MediaReview review;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReviewAuthor(review: review),
            const SizedBox(height: 10),
            Text(
              review.summary,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppTheme.textPrimary,
              ),
            ),
            if (review.votes > 0) ...[
              const SizedBox(height: 8),
              Text(
                context.l10n.reviewLikes(review.likes, review.votes),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
