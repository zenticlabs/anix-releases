import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/profile/view_models/character_detail_view_model.dart';
import 'package:flutter/material.dart';

class CharacterDetailSheet extends StatefulWidget {
  const CharacterDetailSheet({
    super.key,
    required this.viewModel,
    required this.character,
    required this.isSharedFavourite,
    required this.onSelectMedia,
    required this.onOpenUrl,
  });

  /// Owned by `AppRoutes.characterDetail`, not disposed here.
  final CharacterDetailViewModel viewModel;
  final UserCharacterFavourite character;
  final bool isSharedFavourite;
  final ValueChanged<Media> onSelectMedia;
  final ValueChanged<String> onOpenUrl;

  @override
  State<CharacterDetailSheet> createState() => _CharacterDetailSheetState();
}

class _CharacterDetailSheetState extends State<CharacterDetailSheet> {
  CharacterDetailViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final detail = _vm.detail;
    final title = detail?.name ?? widget.character.name;
    final imageUrl = detail?.imageUrl ?? widget.character.imageUrl;
    final externalUrl =
        detail?.siteUrl ??
        widget.character.siteUrl ??
        'https://anilist.co/character/${widget.character.id}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetDragHandle(),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MediaCover(
                    imageUrl: imageUrl,
                    width: 84,
                    height: 118,
                    hero: false,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (detail?.nativeName != null &&
                            detail!.nativeName!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            detail.nativeName!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (widget.isSharedFavourite)
                              _CharPill(
                                icon: AppIcons.heart,
                                label: context.l10n.favoriteInCommon,
                                color: scheme.secondary,
                              ),
                            if (detail != null && detail.favourites > 0)
                              _CharPill(
                                icon: AppIcons.star,
                                label: context.l10n.favoritesCount(
                                  detail.favourites,
                                ),
                                color: AppTheme.scoreAmber,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_vm.isLoading)
                const _CharacterDetailSkeleton()
              else if (_vm.error != null) ...[
                InlineErrorBanner(error: _vm.error!, onRetry: _vm.load),
                const SizedBox(height: 16),
              ] else if (detail != null) ...[
                if (detail.cleanDescription.isNotEmpty) ...[
                  Text(
                    context.l10n.about,
                    style: AppTheme.subSectionTitleStyle,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail.cleanDescription,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.45,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (detail.media.isNotEmpty) ...[
                  Text(
                    context.l10n.mainWorks,
                    style: AppTheme.subSectionTitleStyle,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 166,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: detail.media.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final media = detail.media[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onSelectMedia(media);
                          },
                          child: SizedBox(
                            width: 96,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                MediaCover(
                                  imageUrl: media.bestCover,
                                  coverColorHex: media.coverColorHex,
                                  width: 96,
                                  height: 128,
                                  borderRadius: 12,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  media.title.userPreferred,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    height: 1.15,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onOpenUrl(externalUrl);
                  },
                  icon: const Icon(AppIcons.openExternal, size: 17),
                  label: Text(context.l10n.openOnAniList),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharPill extends StatelessWidget {
  const _CharPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder for the "about" text and works row while the details load.
class _CharacterDetailSkeleton extends StatelessWidget {
  const _CharacterDetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 80, height: 14),
            const SizedBox(height: 10),
            for (var i = 0; i < 4; i++) ...[
              SkeletonBox(
                width: i == 3 ? 180 : double.infinity,
                height: 11,
                borderRadius: 6,
              ),
              const SizedBox(height: 7),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, _) =>
                    const SkeletonBox(width: 96, height: 128, borderRadius: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
