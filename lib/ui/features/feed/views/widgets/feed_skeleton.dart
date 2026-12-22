import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/feed/views/widgets/following_banner_card.dart';
import 'package:flutter/material.dart';

/// The Feed while its first load runs: its real titles over placeholders of
/// each section.
class FeedSkeleton extends StatelessWidget {
  const FeedSkeleton({super.key});

  static Widget _title(String text, {double top = 22}) => Padding(
    padding: EdgeInsets.fromLTRB(16, top, 16, 12),
    child: Text(text, style: AppTheme.sectionTitleStyle),
  );

  static Widget _row(double height, List<Widget> children) => SizedBox(
    height: height,
    child: ListView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: children,
    ),
  );

  @override
  Widget build(BuildContext context) {
    const banner = Padding(
      padding: EdgeInsets.only(right: 10),
      child: SkeletonBox(width: FollowingBannerCard.width, borderRadius: 16),
    );
    return SkeletonScope(
      child: ListView(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _title(context.l10n.following, top: 4),
          _row(82, [
            for (var i = 0; i < 4; i++)
              const Padding(
                padding: EdgeInsets.only(right: 22),
                child: Column(
                  children: [
                    SkeletonBox(width: 54, height: 54, borderRadius: 27),
                    SizedBox(height: 10),
                    SkeletonBox(width: 46, height: 10, borderRadius: 5),
                  ],
                ),
              ),
          ]),
          _title(context.l10n.watchingNow),
          _row(FollowingBannerCard.height, const [banner, banner]),
          _title(context.l10n.activities),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(children: [CoverCardSkeleton(), CoverCardSkeleton()]),
          ),
        ],
      ),
    );
  }
}
