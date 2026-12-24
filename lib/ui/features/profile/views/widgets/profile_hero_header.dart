import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/blurred_cover.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Top of the profile tab: the user's own art (AniList banner, else their
/// first favourite's cover, else their avatar) fading into the page, the
/// actions over it and [child] (the identity) overlapping its bottom.
class ProfileHeroHeader extends StatelessWidget {
  const ProfileHeroHeader({
    super.key,
    required this.bannerUrl,
    required this.fallbackCoverUrl,
    required this.avatarUrl,
    required this.actions,
    required this.child,
    this.leading,
  });

  final String? bannerUrl;
  final String? fallbackCoverUrl;
  final String? avatarUrl;
  final List<Widget> actions;
  final Widget child;

  /// Left of the actions, e.g. a back button on a pushed profile.
  final Widget? leading;

  static const double artHeight = 250;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final banner = _clean(bannerUrl);
    final cover = _clean(fallbackCoverUrl);
    final avatar = _clean(avatarUrl);

    final Widget? art = banner != null
        ? MediaCover(imageUrl: banner, borderRadius: 0, decodeWidth: 1080)
        : cover != null
        ? MediaCover(imageUrl: cover, borderRadius: 0, decodeWidth: 1080)
        : avatar != null
        ? BlurredCover(imageUrl: avatar, opacity: 0.55)
        : null;

    return Stack(
      children: [
        if (art != null)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: artHeight + topInset,
            child: TabPart(
              TabPartKind.picture,
              child: RepaintBoundary(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    art,
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.55, 1],
                          colors: [
                            AppTheme.amoledBlack.withValues(alpha: 0.675),
                            AppTheme.amoledBlack.withValues(alpha: 0.85),
                            AppTheme.amoledBlack,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(top: topInset),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: TabPart(
                  TabPartKind.header,
                  child: Row(
                    children: [
                      if (leading != null) _scrim(leading!),
                      const Spacer(),
                      for (final action in actions)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _scrim(action),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              child,
            ],
          ),
        ),
      ],
    );
  }

  static Widget _scrim(Widget child) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTheme.amoledBlack.withValues(alpha: 0.55),
      shape: BoxShape.circle,
    ),
    child: child,
  );

  static String? _clean(String? url) {
    final trimmed = url?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
