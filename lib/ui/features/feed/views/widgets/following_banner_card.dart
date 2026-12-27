import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/banner_card.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';

/// A title friends are following: its banner (or cover) with the title and
/// who follows it written on the darkened foot.
class FollowingBannerCard extends StatelessWidget {
  const FollowingBannerCard({
    super.key,
    required this.group,
    required this.onTap,
    this.fills = false,
    this.viewerAvatarUrl,
  });

  static const double width = 286;
  static const double height = 132;

  final FollowingMediaGroup group;
  final VoidCallback onTap;

  /// Takes all the width it gets, when it is the only card.
  final bool fills;

  /// Shown first when the viewer follows the title too.
  final String? viewerAvatarUrl;

  @override
  Widget build(BuildContext context) => BannerCard(
    media: group.media,
    title: group.media.title.userPreferred,
    width: fills ? double.infinity : width,
    onTap: onTap,
    line: Row(
      children: [
        _Faces(
          urls: [
            if (group.includesViewer) ?viewerAvatarUrl,
            for (final entry in group.entries) entry.user.avatarUrl,
          ],
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            group.watchersLabel(context.l10n),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BannerCard.lineStyle,
          ),
        ),
      ],
    ),
  );
}

/// Up to three overlapping avatars.
class _Faces extends StatelessWidget {
  const _Faces({required this.urls});

  final List<String?> urls;

  static const double _size = 20;
  static const double _edge = 2;
  static const double _step = 15;

  @override
  Widget build(BuildContext context) {
    final shown = urls.take(3).toList();
    return SizedBox(
      height: _size + _edge * 2,
      width: _size + _edge * 2 + (shown.length - 1) * _step,
      child: Stack(
        children: [
          for (final (i, url) in shown.indexed)
            Positioned(
              left: i * _step,
              child: Container(
                padding: const EdgeInsets.all(_edge),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.surfaceBase,
                ),
                child: ClipOval(
                  child: MediaCover(
                    imageUrl: url,
                    width: _size,
                    height: _size,
                    borderRadius: _size / 2,
                    hero: false,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
