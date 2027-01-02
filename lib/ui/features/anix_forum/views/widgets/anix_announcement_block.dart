import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// The newest announcement on top of AniX's forum, which leads to all.
class AniXAnnouncementBlock extends StatelessWidget {
  const AniXAnnouncementBlock({
    super.key,
    required this.announcement,
    required this.onTap,
  });

  final AniXAnnouncement announcement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final said = announcement.textIn(
      Localizations.localeOf(context).languageCode,
    );
    return Semantics(
      button: true,
      child: Material(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Icon(
                      AppIcons.announcement,
                      size: 18,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    Expanded(
                      child: Text(
                        [
                          l10n.aniXAnnouncement,
                          forumDate(l10n, announcement.createdAt),
                        ].where((text) => text.isNotEmpty).join(', '),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronRight,
                      size: 16,
                      color: AppTheme.textMuted,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  said.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  plainReviewText(said.blocks),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppTheme.textReading,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
