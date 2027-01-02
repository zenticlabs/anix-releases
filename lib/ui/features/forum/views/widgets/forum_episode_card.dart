import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// The discussion of an episode or chapter as the cover of its title, with
/// which one it is on the cover's foot.
class ForumEpisodeCard extends StatelessWidget {
  const ForumEpisodeCard({
    super.key,
    required this.thread,
    required this.onTap,
    this.width,
  });

  final ForumThread thread;
  final VoidCallback onTap;

  /// Null fills its place in a grid.
  final double? width;

  static const double _radius = 14;
  static const double _coverRatio = 128 / 182;
  static const TextStyle _titleStyle = TextStyle(
    fontSize: 13.5,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
  );
  static const TextStyle _countStyle = TextStyle(
    fontSize: 12,
    height: 1.4,
    color: AppTheme.textMuted,
    fontFeatures: AppTheme.tabularFigures,
  );

  /// How tall one of that [width] is, at most.
  static double heightFor(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    double lines(TextStyle style, int count) =>
        scaler.scale(style.fontSize!) * style.height! * count;
    return width / _coverRatio +
        10 +
        lines(_titleStyle, 2) +
        lines(_countStyle, 1) +
        2;
  }

  String _part(BuildContext context) {
    final l10n = context.l10n;
    final media = thread.media;
    final part = thread.part;
    if (part == null) return mediaFormatLabel(l10n, media?.format);
    final label = media?.type == MediaType.manga
        ? l10n.chapterReached(part.from)
        : l10n.episodeReached(part.from);
    return part.to == null ? label : '$label–${part.to}';
  }

  @override
  Widget build(BuildContext context) {
    final media = thread.media;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: _coverRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MediaCover(
                      imageUrl: media?.bestCover,
                      coverColorHex: media?.coverColorHex,
                      hero: false,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: CoverFoot(
                        radius: _radius,
                        child: Text(_part(context), style: CoverFoot.textStyle),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                thread.workTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _titleStyle,
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.forumReplies(thread.replyCount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _countStyle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
