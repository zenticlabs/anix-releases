import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:flutter/material.dart';

/// Someone with the title on their list: who, how it goes (its dot has the
/// status' color of the Stats tab) and what they gave it. As wide as what
/// it says.
class FollowingEntryCard extends StatelessWidget {
  const FollowingEntryCard({
    super.key,
    required this.entry,
    required this.media,
    required this.accent,
    required this.onTap,
  });

  final FollowingMediaEntry entry;
  final Media media;
  final Color accent;
  final VoidCallback onTap;

  /// The longest a name or a status goes before it is cut.
  static const double _maxTextWidth = 150;

  /// How far they are says something only halfway through.
  bool get _showsProgress =>
      entry.progress > 0 &&
      entry.status != MediaListStatus.completed &&
      entry.status != MediaListStatus.planning;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Everyone scores in their own system: written in the viewer's.
    final score = AppScoreBadge.inferScore100(
      entry.score,
      scoreFormat: entry.user.scoreFormat,
    );
    final status = entry.status.labelFor(l10n, media.type);
    return Semantics(
      button: true,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: AppTheme.coverCardDecoration(radius: 16),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
              child: Row(
                children: [
                  MediaCover(
                    imageUrl: entry.user.avatarUrl,
                    width: 40,
                    height: 40,
                    borderRadius: 20,
                    hero: false,
                  ),
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _maxTextWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          entry.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 6,
                          children: [
                            _dot(),
                            Flexible(
                              child: Text(
                                _showsProgress
                                    ? '$status • ${entry.progress} '
                                          '${media.unitLabel(l10n)}'
                                    : status,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                    ),
                  ),
                  if (score > 0) ...[
                    const SizedBox(width: 14),
                    StarScore(score.round(), fontSize: 14),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dot() => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTheme.listStatusColor(entry.status.apiValue, accent: accent),
      shape: BoxShape.circle,
    ),
    child: const SizedBox.square(dimension: 7),
  );
}
