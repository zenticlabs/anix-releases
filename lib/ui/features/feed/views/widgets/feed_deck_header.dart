import 'package:anix/domain/models/feed_activity_deck_group.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_action.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_card.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_activity_user_header.dart';
import 'package:anix/ui/features/feed/views/widgets/feed_deck_mosaic.dart';
import 'package:flutter/material.dart';

/// The summary of a deck ("Watched eps. 27 – 33 of Gintama", or "Updated
/// 11 anime" over the latest titles): the same in
/// both states, so it stays put while the deck opens below it. [expansion]
/// (0 closed → 1 open) turns the chevron and fades the "+N" hint and the
/// deck's combined likes/replies, which the opened activities show one by one.
/// Has no [Material] of its own: the deck card provides it.
class FeedDeckHeader extends StatelessWidget {
  const FeedDeckHeader({
    super.key,
    required this.group,
    required this.media,
    required this.now,
    required this.expansion,
    required this.isExpanded,
    required this.onTap,
    required this.onToggleExpand,
    required this.onTapMedia,
    this.onTapUser,
    this.onLongPress,
    this.selectionMode = false,
    this.canSelect = false,
    this.selectedCount = 0,
  });

  final FeedActivityDeckGroup group;
  final Media media;
  final DateTime now;
  final Animation<double> expansion;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback onToggleExpand;
  final ValueChanged<Media> onTapMedia;
  final VoidCallback? onTapUser;
  final VoidCallback? onLongPress;
  final bool selectionMode;
  final bool canSelect;
  final int selectedCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final hasSelection = selectedCount > 0;
    final allSelected = selectedCount == group.count;
    final collapsedOnly = ReverseAnimation(expansion);

    final titles = group.titles;
    final isMultiTitle = group.isMultiTitle;

    final expandToggle = Semantics(
      button: true,
      label: isExpanded
          ? l10n.collapse
          : l10n.feedDeckShowActivities(group.count),
      excludeSemantics: true,
      child: InkWell(
        onTap: onToggleExpand,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Several titles: the summary already counts them.
              if (!isMultiTitle)
                FadeTransition(
                  opacity: collapsedOnly,
                  child: Text(
                    '+${group.count - 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ),
              const SizedBox(width: 2),
              RotationTransition(
                turns: Tween<double>(begin: 0, end: 0.5).animate(expansion),
                child: const Icon(
                  AppIcons.chevronDown,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final trailing = (selectionMode && canSelect) || hasSelection
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              expandToggle,
              const SizedBox(width: 4),
              Icon(
                allSelected
                    ? AppIcons.checkCircle
                    : (hasSelection
                          ? AppIcons.minusCircleFilled
                          : AppIcons.radioOff),
                size: 18,
                color: hasSelection ? scheme.primary : AppTheme.textMuted,
              ),
            ],
          )
        : expandToggle;

    final socialColor = group.totalReplies > 0
        ? scheme.primary
        : AppTheme.textSecondary;
    final likeColor = (group.anyLiked || group.totalLikes > 0)
        ? scheme.error
        : AppTheme.textSecondary;

    final hasReactions = group.totalReplies > 0 || group.totalLikes > 0;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 138),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 96,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (isMultiTitle)
                      // Positioned: the covers never set the card's height.
                      Positioned.fill(
                        child: FeedDeckMosaic(
                          media: [for (final title in titles) ?title.media],
                        ),
                      )
                    else
                      MediaCover(
                        imageUrl: media.bestCover,
                        coverColorHex: media.coverColorHex,
                        borderRadius: 0,
                      ),
                    if (!selectionMode && !isMultiTitle)
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(onTap: () => onTapMedia(media)),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FeedActivityUserHeader(
                              user: group.user,
                              avatarSize: FeedActivityCard.cardAvatarSize,
                              avatarRadius: FeedActivityCard.cardAvatarRadius,
                              onTap: selectionMode ? null : onTapUser,
                              trailing: trailing,
                            ),
                            const SizedBox(height: 8),
                            _summary(l10n, titles),
                            if (isMultiTitle) ...[
                              const SizedBox(height: 3),
                              Text(
                                l10n.feedDeckTitles(
                                  titles[0].media!.title.userPreferred,
                                  titles[1].media!.title.userPreferred,
                                  titles.length - 2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _timeRange(l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                                fontFeatures: AppTheme.tabularFigures,
                              ),
                            ),
                          ),
                          if (!isMultiTitle || hasReactions)
                            FadeTransition(
                              opacity: collapsedOnly,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FeedAction(
                                    icon: AppIcons.comment,
                                    count: group.totalReplies,
                                    color: socialColor,
                                  ),
                                  FeedAction(
                                    icon: group.anyLiked
                                        ? AppIcons.heart
                                        : AppIcons.heartOutline,
                                    count: group.totalLikes,
                                    color: likeColor,
                                  ),
                                ],
                              ),
                            )
                          else
                            const SizedBox(height: 44),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary(AppLocalizations l10n, List<FeedActivityDeckGroup> titles) {
    final String prefix;
    final String subject;
    if (group.isMultiTitle) {
      final types = {for (final title in titles) title.media?.type};
      prefix = group.titlesPrefix(l10n);
      subject = types.length > 1
          ? l10n.feedDeckTitleCount(titles.length)
          : types.first == MediaType.manga
          ? l10n.feedDeckMangaCount(titles.length)
          : l10n.feedDeckAnimeCount(titles.length);
    } else {
      prefix = group.summaryPrefix(l10n);
      subject = media.title.userPreferred;
    }
    return Text.rich(
      TextSpan(
        style: const TextStyle(
          fontSize: 14,
          color: AppTheme.textSecondary,
          height: 1.38,
        ),
        children: [
          TextSpan(text: prefix),
          TextSpan(
            text: subject,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  /// "2h ago", "1–3d ago", or "5h ago – 2d ago" across units.
  String _timeRange(AppLocalizations l10n) {
    final latest = group.latest.createdDate;
    final oldest = group.oldest.createdDate;
    final from = now.difference(latest);
    final to = now.difference(oldest);
    if (from.inDays >= 1 && to.inDays < 30 && from.inDays != to.inDays) {
      return l10n.timeAgoDaysRange(from.inDays, to.inDays);
    }
    if (from.inHours >= 1 && to.inHours < 24 && from.inHours != to.inHours) {
      return l10n.timeAgoHoursRange(from.inHours, to.inHours);
    }
    final latestText = formatActivityRelativeTime(l10n, latest, now);
    final oldestText = formatActivityRelativeTime(l10n, oldest, now);
    return latestText == oldestText ? latestText : '$latestText – $oldestText';
  }
}
