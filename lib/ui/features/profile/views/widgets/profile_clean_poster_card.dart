import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

class ProfileCleanPosterCard extends StatelessWidget {
  const ProfileCleanPosterCard({
    super.key,
    required this.imageUrl,
    required this.onTap,
    this.width = 92,
    this.aspectRatio = 0.70,
    this.isShared = false,
    this.compactSharedBadge = false,
    this.inMyList = false,
    this.title,
  });

  final String? imageUrl;
  final VoidCallback onTap;
  final double width;
  final double aspectRatio;
  final bool isShared;
  final bool compactSharedBadge;
  final bool inMyList;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1),
                      child: MediaCover(imageUrl: imageUrl, borderRadius: 13),
                    ),
                  ),
                  if (isShared && compactSharedBadge)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xDE0A0C10),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: scheme.secondary.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Icon(
                          AppIcons.heart,
                          size: 10,
                          color: scheme.secondary,
                        ),
                      ),
                    )
                  else if (isShared)
                    Positioned(
                      top: 5,
                      left: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xEB0A0C10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: scheme.secondary.withValues(alpha: 0.65),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              AppIcons.heart,
                              size: 9.5,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 2.5),
                            Text(
                              context.l10n.common,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (inMyList)
                    Positioned(
                      left: 5,
                      bottom: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xDE0A0C10),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          AppIcons.bookmarkFilled,
                          size: 10,
                          color: scheme.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: 5),
              Text(
                title!,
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
          ],
        ),
      ),
    );
  }
}
