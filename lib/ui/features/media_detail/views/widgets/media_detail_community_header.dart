import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// A section's title on the Community tab, with the way to all it has.
class MediaDetailCommunityHeader extends StatelessWidget {
  const MediaDetailCommunityHeader({
    super.key,
    required this.title,
    required this.topGap,
    this.onSeeAll,
  });

  final String title;

  /// Above the title's text.
  final double topGap;

  /// Null when all there is shows already.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Padding(
    // The 44 px tall button brings part of the space with it.
    padding: EdgeInsets.only(top: onSeeAll == null ? topGap : topGap - 12),
    child: Row(
      children: [
        Expanded(child: MediaDetailSectionTitle(title)),
        if (onSeeAll case final onSeeAll?)
          TextButton(
            onPressed: onSeeAll,
            style: TextButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.only(left: 12),
            ),
            child: Text(context.l10n.seeAll),
          ),
      ],
    ),
  );
}
