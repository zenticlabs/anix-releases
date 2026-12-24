import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A review in a card of its own, among other sections of a page: who, what
/// they gave, their summary and how it was received. A tap opens it.
class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review, required this.onTap});

  final MediaReview review;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppTheme.coverCardDecoration(),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AuthorLine(
                  user: review.user,
                  date: review.createdAt > 0
                      ? DateFormat.yMMMd(
                          l10n.localeName,
                        ).format(review.createdDate)
                      : '',
                  avatarSize: 38,
                  trailing: review.score > 0
                      ? StarScore(review.score, fontSize: 14.5)
                      : null,
                ),
                const SizedBox(height: 11),
                Text(
                  review.summary,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                if (review.votes > 0) ...[
                  const SizedBox(height: 11),
                  Row(
                    spacing: 6,
                    children: [
                      const Icon(
                        AppIcons.like,
                        size: 15,
                        color: AppTheme.textSecondary,
                      ),
                      Expanded(
                        child: Text(
                          l10n.reviewLikes(review.likes, review.votes),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                            fontFeatures: AppTheme.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
