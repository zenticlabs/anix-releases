import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/favourite_button.dart';
import 'package:flutter/material.dart';

/// The buttons over a title's picture, always in place. Once the header has
/// scrolled away ([solidity] 1) they sit on the page's color, with the name.
class MediaDetailAppBar extends StatelessWidget {
  const MediaDetailAppBar({
    super.key,
    required this.media,
    required this.solidity,
    required this.isFavourite,
    required this.onToggleFavourite,
    required this.onOpenUrl,
  });

  final Media media;
  final double solidity;
  final bool? isFavourite;
  final VoidCallback onToggleFavourite;
  final ValueChanged<String> onOpenUrl;

  static final IconButtonThemeData _round = IconButtonThemeData(
    style: IconButton.styleFrom(
      backgroundColor: AppTheme.surfaceElevated,
      disabledBackgroundColor: AppTheme.surfaceElevated,
      foregroundColor: AppTheme.textPrimary,
      fixedSize: const Size.square(44),
      minimumSize: const Size.square(44),
      padding: EdgeInsets.zero,
      iconSize: 21,
      shape: const CircleBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final siteUrl = media.siteUrl ?? '';
    return ColoredBox(
      color: AppTheme.amoledBlack.withValues(alpha: solidity),
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: SizedBox(
          height: kToolbarHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: IconButtonTheme(
              data: _round,
              child: Row(
                spacing: 10,
                children: [
                  if (Navigator.canPop(context))
                    IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(AppIcons.chevronLeft),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                    ),
                  Expanded(
                    child: solidity == 0
                        ? const SizedBox.shrink()
                        // The header already says it.
                        : ExcludeSemantics(
                            child: Text(
                              media.title.userPreferred,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary.withValues(
                                  alpha: solidity,
                                ),
                              ),
                            ),
                          ),
                  ),
                  FavouriteButton(
                    isFavourite: isFavourite,
                    onPressed: onToggleFavourite,
                  ),
                  if (siteUrl.isNotEmpty)
                    IconButton(
                      onPressed: () => onOpenUrl(siteUrl),
                      icon: const Icon(AppIcons.openExternal),
                      tooltip: context.l10n.openOnAniList,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
