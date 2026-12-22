import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';

import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A notification on the page between hairlines: avatar or cover, headline,
/// an optional excerpt and when it happened; a dot marks unread ones. Several
/// episodes of a title share one row that opens into the list of episodes.
class NotificationRow extends StatefulWidget {
  const NotificationRow({
    super.key,
    required this.group,
    required this.now,
    required this.onTap,
  });

  final NotificationGroup group;
  final DateTime now;
  final ValueChanged<AppNotification> onTap;

  @override
  State<NotificationRow> createState() => _NotificationRowState();
}

class _NotificationRowState extends State<NotificationRow> {
  bool _expanded = false;

  static const double _leadingWidth = 46;
  static const double _gap = 12;

  String _ago(AppNotification item) =>
      formatActivityRelativeTime(context.l10n, item.createdDate, widget.now);

  Widget _buildLeading(AppNotification item) {
    final user = item.user;
    final media = item.media;
    if (user != null) {
      return MediaCover(
        imageUrl: user.avatarUrl,
        width: _leadingWidth,
        height: _leadingWidth,
        borderRadius: _leadingWidth / 2,
      );
    }
    if (media != null) {
      return MediaCover(
        imageUrl: media.bestCover,
        coverColorHex: media.coverColorHex,
        width: _leadingWidth,
        height: 64,
        borderRadius: 8,
      );
    }
    return Container(
      width: _leadingWidth,
      height: _leadingWidth,
      decoration: const BoxDecoration(
        color: AppTheme.surfaceElevated,
        shape: BoxShape.circle,
      ),
      child: const Icon(
        AppIcons.sparkle,
        size: 20,
        color: AppTheme.textSecondary,
      ),
    );
  }

  TextSpan _headline(AppNotification item) {
    final l10n = context.l10n;
    const strong = TextStyle(
      color: AppTheme.textPrimary,
      fontWeight: FontWeight.w700,
    );
    final group = widget.group;
    final range = group.episodeRange;
    return TextSpan(
      children: [
        if (group.isGrouped) ...[
          TextSpan(
            text: range != null
                ? l10n.notifEpisodeRange(range.first, range.last)
                : l10n.notifEpisodeCount(group.items.length),
            style: strong,
          ),
          TextSpan(text: l10n.notifEpisodesOfJoin),
        ] else
          TextSpan(text: item.headlinePrefix(l10n)),
        TextSpan(text: item.highlightText, style: strong),
        TextSpan(
          text: group.isGrouped
              ? l10n.notifAiredMany
              : item.headlineSuffix(l10n),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    final item = group.latest;
    final excerpt = group.isGrouped ? null : item.detail;
    final hasTarget =
        (item.activityId ?? 0) > 0 || item.media != null || item.user != null;
    final meta = group.isGrouped
        ? '${_ago(item)} · ${context.l10n.notifCount(group.items.length)}'
        : _ago(item);

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.surfaceElevated)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            expanded: group.isGrouped ? _expanded : null,
            child: InkWell(
              onTap: group.isGrouped
                  ? () {
                      HapticFeedback.selectionClick();
                      setState(() => _expanded = !_expanded);
                    }
                  : hasTarget
                  ? () => widget.onTap(item)
                  : null,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    _buildLeading(item),
                    const SizedBox(width: _gap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            _headline(item),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.35,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (excerpt != null && excerpt.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              excerpt,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.35,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 3),
                          Text(
                            meta,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textMuted,
                              fontFeatures: AppTheme.tabularFigures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (group.hasUnread) ...[
                      const SizedBox(width: 10),
                      Semantics(
                        label: context.l10n.notifUnread,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                    if (group.isGrouped) ...[
                      const SizedBox(width: 10),
                      AnimatedRotation(
                        turns: _expanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        child: const Icon(
                          AppIcons.chevronDown,
                          size: 18,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: group.isGrouped && _expanded
                ? Padding(
                    padding: const EdgeInsets.only(
                      left: _leadingWidth + _gap,
                      bottom: 6,
                    ),
                    child: Column(
                      children: [
                        for (final episode in group.items)
                          _EpisodeLine(
                            episode: episode.episode ?? 0,
                            ago: _ago(episode),
                            onTap: () => widget.onTap(episode),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _EpisodeLine extends StatelessWidget {
  const _EpisodeLine({
    required this.episode,
    required this.ago,
    required this.onTap,
  });

  final int episode;
  final String ago;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.notifEpisodeNumber(episode),
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.textPrimary,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              ago,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMuted,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
