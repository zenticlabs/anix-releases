import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// Someone who made the title, in a small card: photo, name and role.
class MediaStaffCard extends StatelessWidget {
  const MediaStaffCard({super.key, required this.person, required this.onTap});

  final MediaStaffMember person;
  final VoidCallback onTap;

  static const double _photoWidth = 58;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppTheme.coverCardDecoration(radius: 16),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 84),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: _photoWidth,
                  child: MediaCover(
                    imageUrl: person.imageUrl,
                    width: _photoWidth,
                    borderRadius: 0,
                    alignment: Alignment.topCenter,
                    hero: false,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(_photoWidth + 10, 8, 8, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        person.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        person.role,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.25,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
