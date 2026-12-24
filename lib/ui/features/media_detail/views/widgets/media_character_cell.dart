import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// A character in a grid, with the face and name of who voices them; the
/// face is a tap of its own.
class MediaCharacterCell extends StatelessWidget {
  const MediaCharacterCell({
    super.key,
    required this.character,
    required this.onTap,
    this.voice,
    this.onTapVoice,
  });

  final MediaCharacter character;
  final MediaVoice? voice;
  final VoidCallback onTap;
  final VoidCallback? onTapVoice;

  /// How far the face hangs below the picture.
  static const double _overhang = 10;

  @override
  Widget build(BuildContext context) {
    final voice = this.voice;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // The stack holds the overhang too: outside of it no tap counts.
                Padding(
                  padding: const EdgeInsets.only(bottom: _overhang),
                  child: AspectRatio(
                    aspectRatio: 112 / 152,
                    child: MediaCover(
                      imageUrl: character.imageUrl,
                      width: double.infinity,
                      alignment: Alignment.topCenter,
                      hero: false,
                    ),
                  ),
                ),
                if (voice != null)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Semantics(
                      button: true,
                      label: voice.name,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onTapVoice,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(10, 10, 4, 0),
                          child: _VoiceFace(voice.imageUrl),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              // Off the face, which hangs over the picture's foot.
              padding: EdgeInsets.only(right: voice == null ? 0 : 6),
              child: Text(
                character.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            if (voice != null)
              Text(
                voice.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VoiceFace extends StatelessWidget {
  const _VoiceFace(this.imageUrl);

  final String? imageUrl;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    // A ring of the page's color sets it apart from the picture.
    decoration: const BoxDecoration(
      color: AppTheme.amoledBlack,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: MediaCover(
        imageUrl: imageUrl,
        width: 38,
        height: 38,
        borderRadius: 19,
        alignment: Alignment.topCenter,
        hero: false,
      ),
    ),
  );
}
