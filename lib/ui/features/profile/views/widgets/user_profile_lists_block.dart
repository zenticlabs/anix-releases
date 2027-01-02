import 'dart:math' as math;

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// The way from a person's profile to their list: how many titles it has and
/// the last ones they touched, which the profile already brings.
class UserProfileListsBlock extends StatelessWidget {
  const UserProfileListsBlock({
    super.key,
    required this.data,
    required this.onTap,
  });

  final FullUserProfileData data;
  final VoidCallback onTap;

  static const int _covers = 5;
  static const double _gap = 8;

  List<Media> get _latest {
    final byId = <int, Media>{};
    for (final activity in data.activities) {
      final media = activity.media;
      if (media != null) byId.putIfAbsent(media.id, () => media);
    }
    return byId.values.take(_covers).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final latest = _latest;
    final profile = data.profile;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SolidBlock(
        padding: EdgeInsets.zero,
        child: Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(l10n.lists, style: AppTheme.subSectionTitleStyle),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${l10n.anime} ${formatStatsInt(l10n, profile.animeStats.count)}'
                          '  •  ${l10n.manga} ${formatStatsInt(l10n, profile.mangaStats.count)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      const Icon(
                        AppIcons.chevronRight,
                        size: 18,
                        color: AppTheme.textMuted,
                      ),
                    ],
                  ),
                  if (latest.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    ExcludeSemantics(child: _row(latest)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Few covers keep the size of five.
  Widget _row(List<Media> latest) => LayoutBuilder(
    builder: (context, constraints) {
      final width = math.max(
        0.0,
        (constraints.maxWidth - _gap * (_covers - 1)) / _covers,
      );
      return Row(
        spacing: _gap,
        children: [
          for (final media in latest)
            MediaCover(
              imageUrl: media.bestCover,
              coverColorHex: media.coverColorHex,
              width: width,
              height: width * 1.4,
              borderRadius: 8,
              hero: false,
            ),
        ],
      );
    },
  );
}
