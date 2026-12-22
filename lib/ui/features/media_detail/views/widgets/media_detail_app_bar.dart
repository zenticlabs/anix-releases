import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_favourite_button.dart';
import 'package:flutter/material.dart';

/// The title's banner behind the favourite and "open on AniList" buttons.
class MediaDetailAppBar extends StatelessWidget {
  const MediaDetailAppBar({
    super.key,
    required this.media,
    required this.accent,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onOpenUrl,
  });

  final Media media;
  final Color accent;
  final bool? isFavourite;
  final VoidCallback onToggleFavourite;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 235,
      pinned: true,
      backgroundColor: AppTheme.amoledBlack,
      actions: [
        MediaFavouriteButton(
          isFavourite: isFavourite,
          onPressed: onToggleFavourite,
        ),
        if (media.siteUrl != null && media.siteUrl!.isNotEmpty)
          IconButton(
            onPressed: () => onOpenUrl(media.siteUrl!),
            icon: const Icon(AppIcons.openExternal),
            tooltip: context.l10n.openOnAniList,
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (media.bannerImage != null)
              MediaCover(
                imageUrl: media.bannerImage,
                coverColorHex: media.coverColorHex,
                borderRadius: 0,
                decodeWidth: 1080,
              )
            else
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      accent.withValues(alpha: 0.45),
                      AppTheme.amoledBlack,
                    ],
                  ),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    accent.withValues(alpha: 0.22),
                    AppTheme.amoledBlack,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
