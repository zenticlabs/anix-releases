import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/star_score.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// The top of a title's page: its banner up to the screen's edge, the cover
/// over its foot and, beside it, the name, one line of facts, the score and
/// the trailer; below them the next episode, when one is coming.
class MediaDetailHeader extends StatelessWidget {
  const MediaDetailHeader({
    super.key,
    required this.media,
    required this.accent,
    required this.scrollController,
    required this.onOpenUrl,
    this.coverHeroTag,
  });

  final Media media;
  final Color accent;

  /// The page's: the banner goes up slower than the rest.
  final ScrollController scrollController;
  final ValueChanged<String> onOpenUrl;

  /// The tag of the cover this screen was opened from ([CoverHero.tagFor]).
  final Object? coverHeroTag;

  static const double _bannerHeight = 268;
  static const double _coverTop = 199;

  /// The whole name always shows: a long one is written smaller.
  static double _nameSize(String name) => name.length > 66
      ? 17.5
      : name.length > 42
      ? 20
      : 24;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: _bannerHeight,
          child: _RecedingBanner(
            scrollController: scrollController,
            child: _Banner(media: media),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            mediaDetailInset,
            _coverTop,
            mediaDetailInset,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 14,
                children: [
                  _cover(),
                  Expanded(child: _about(context)),
                ],
              ),
              if (media.nextAiringEpisode case final next?) ...[
                const SizedBox(height: 14),
                _nextEpisode(context, next),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _cover() => DecoratedBox(
    position: DecorationPosition.foreground,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.borderSubtle),
    ),
    child: CoverHero.destination(
      tag: coverHeroTag,
      child: MediaCover(
        imageUrl: media.bestCover,
        coverColorHex: media.coverColorHex,
        width: 126,
        height: 184,
        borderRadius: 16,
        hero: false,
      ),
    ),
  );

  Widget _about(BuildContext context) {
    final l10n = context.l10n;
    final name = media.title.userPreferred;
    final score = media.averageScore;
    final premiere = media.premiereLine(l10n);
    final trailerUrl = media.trailer?.launchUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: TextStyle(
            fontSize: _nameSize(name),
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            height: 1.18,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          media.headline(l10n),
          style: const TextStyle(
            fontSize: 13,
            height: 1.35,
            color: AppTheme.textSecondary,
          ),
        ),
        if (score != null || premiere != null || trailerUrl != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: score != null
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: StarScore(score, fontSize: 17),
                      )
                    : Text(
                        premiere ?? '',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
              ),
              if (trailerUrl != null)
                _TrailerPill(onTap: () => onOpenUrl(trailerUrl)),
            ],
          ),
        ],
      ],
    );
  }

  Widget _nextEpisode(BuildContext context, AiringEpisode next) => Row(
    spacing: 8,
    children: [
      Icon(AppIcons.clock, size: 18, color: accent),
      Expanded(
        child: Text(
          context.l10n.detailNextEpisode(
            next.episode,
            next.countdownLabel(context.l10n),
          ),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: accent,
          ),
        ),
      ),
    ],
  );
}

/// Leaves [child] behind as the page scrolls, at half its speed, while the
/// page's color covers it.
class _RecedingBanner extends StatelessWidget {
  const _RecedingBanner({required this.scrollController, required this.child});

  final ScrollController scrollController;
  final Widget child;

  /// Where the page's color starts to show, and where nothing else does:
  /// before the list button reaches the banner.
  static const double _fadeStart = 30;
  static const double _fadeEnd = 190;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: scrollController,
    child: RepaintBoundary(child: child),
    builder: (context, child) {
      final scrolled = scrollController.hasClients
          ? scrollController.offset.clamp(0.0, _fadeEnd)
          : 0.0;
      final veil = ((scrolled - _fadeStart) / (_fadeEnd - _fadeStart)).clamp(
        0.0,
        1.0,
      );
      return Transform.translate(
        offset: Offset(0, scrolled / 2),
        // A veil, not an opacity: no layer per frame.
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            color: AppTheme.amoledBlack.withValues(alpha: veil),
          ),
          child: child,
        ),
      );
    },
  );
}

/// The banner with its own colors, dark behind the status bar and fading
/// into the page; without one, the cover takes its place.
class _Banner extends StatelessWidget {
  const _Banner({required this.media});

  final Media media;

  @override
  Widget build(BuildContext context) {
    final banner = media.bannerImage;
    Color shade(double alpha) => AppTheme.amoledBlack.withValues(alpha: alpha);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Ends a little above the shade, whose last row may be see-through.
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: MediaCover(
            imageUrl: banner ?? media.bestCover,
            coverColorHex: media.coverColorHex,
            borderRadius: 0,
            decodeWidth: 1080,
            alignment: banner == null
                ? const Alignment(0, -0.5)
                : Alignment.center,
            hero: false,
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.32, 0.5, 0.8, 0.985],
              colors: [
                shade(0.6),
                shade(0.08),
                shade(0.12),
                shade(0.7),
                AppTheme.amoledBlack,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TrailerPill extends StatelessWidget {
  const _TrailerPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onTap,
    // 36 px tall to the eye, 44 to the finger.
    style: TextButton.styleFrom(
      backgroundColor: AppTheme.surfaceElevated,
      foregroundColor: AppTheme.textPrimary,
      minimumSize: const Size(44, 36),
      padding: const EdgeInsets.fromLTRB(11, 0, 14, 0),
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: const StadiumBorder(),
    ),
    icon: const Icon(AppIcons.play, size: 15),
    label: Text(
      context.l10n.trailer,
      style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
    ),
  );
}
