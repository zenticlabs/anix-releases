import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// A title's banner (or cover) with a [title] and a [line] on its darkened
/// foot, for rows that scroll sideways. As tall as its parent makes it.
class BannerCard extends StatelessWidget {
  const BannerCard({
    super.key,
    required this.media,
    required this.title,
    required this.line,
    required this.onTap,
    this.titleLines = 1,
    this.width = 286,
    this.hero = true,
  });

  final Media media;
  final String title;
  final Widget line;
  final VoidCallback onTap;
  final int titleLines;
  final double width;

  /// Whether the picture flies to the page of the title.
  final bool hero;

  /// The style of a [line] that is text.
  static TextStyle get lineStyle => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary.withValues(alpha: 0.8),
    fontFeatures: AppTheme.tabularFigures,
  );

  @override
  Widget build(BuildContext context) {
    const foot = AppTheme.amoledBlack;
    return SizedBox(
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            MediaCover(
              imageUrl: media.bannerImage ?? media.bestCover,
              coverColorHex: media.coverColorHex,
              borderRadius: 16,
              decodeWidth: 1900,
              heroUrl: media.bestCover,
              hero: hero,
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0, 0.58, 1],
                    colors: [
                      foot.withValues(alpha: 0),
                      foot.withValues(alpha: 0.86),
                      foot.withValues(alpha: 0.96),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 44, 13, 11),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        title,
                        maxLines: titleLines,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 5),
                      line,
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
