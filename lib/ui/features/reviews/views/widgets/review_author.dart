import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Who wrote a review and when, with the score they gave the title.
class ReviewAuthor extends StatelessWidget {
  const ReviewAuthor({super.key, required this.review, this.onTap});

  final MediaReview review;

  /// Opens their profile.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final score = review.score.toDouble();
    return AuthorLine(
      user: review.user,
      date: review.createdAt > 0
          ? DateFormat.yMMMd(context.l10n.localeName).format(review.createdDate)
          : '',
      onTap: onTap,
      trailing: score > 0
          ? AppScoreBadge(
              score100: score,
              displayText: AppScoreBadge.communityText(score),
              contextType: AppScoreContext.table,
              fontSize: 14,
            )
          : null,
    );
  }
}
