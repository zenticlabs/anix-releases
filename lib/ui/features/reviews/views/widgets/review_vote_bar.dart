import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Asks whether the review was any good, at its end. Tapping the chosen
/// answer takes it back.
class ReviewVoteBar extends StatelessWidget {
  const ReviewVoteBar({super.key, required this.review, required this.onVote});

  final MediaReview review;

  /// Null leaves the question out: only the numbers show.
  final ValueChanged<ReviewVote>? onVote;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onVote != null)
                Text(
                  l10n.reviewQuestion,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              if (review.votes > 0)
                Text(
                  l10n.reviewLikes(review.likes, review.votes),
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.5,
                    color: AppTheme.textSecondary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
            ],
          ),
        ),
        if (onVote case final onVote?) ...[
          _button(
            context,
            ReviewVote.liked,
            AppIcons.like,
            AppIcons.likeFilled,
            l10n.reviewLike,
            onVote,
          ),
          _button(
            context,
            ReviewVote.disliked,
            AppIcons.dislike,
            AppIcons.dislikeFilled,
            l10n.reviewDislike,
            onVote,
          ),
        ],
      ],
    );
  }

  Widget _button(
    BuildContext context,
    ReviewVote vote,
    IconData icon,
    IconData selectedIcon,
    String label,
    ValueChanged<ReviewVote> onVote,
  ) {
    final isSelected = review.vote == vote;
    return IconButton(
      onPressed: () => onVote(isSelected ? ReviewVote.none : vote),
      isSelected: isSelected,
      icon: Icon(icon, color: AppTheme.textSecondary),
      selectedIcon: Icon(
        selectedIcon,
        color: Theme.of(context).colorScheme.primary,
      ),
      tooltip: label,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
    );
  }
}
