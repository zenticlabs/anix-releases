import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// The synopsis and the facts before they arrive: their titles, already in
/// place, over boxes of the size of what comes.
class MediaDetailOverviewSkeleton extends StatelessWidget {
  const MediaDetailOverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scaler = MediaQuery.textScalerOf(context);
    final isLargeText = scaler.scale(10) > 13;
    return SkeletonScope(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          MediaDetailSectionTitle(l10n.synopsis),
          const SizedBox(height: 8),
          for (final width in const [1.0, 0.94, 0.98, 0.6])
            SizedBox(
              height: scaler.scale(13.5) * 1.5,
              child: _bar(width: width, height: 11),
            ),
          // "Read more".
          SizedBox(height: 12 + scaler.scale(12.5) * 1.3),
          MediaDetailSectionHeader(title: l10n.mediaInformation),
          for (var row = 0; row < 3; row++)
            Row(
              spacing: 12,
              children: [
                const Expanded(child: _FactSkeleton()),
                if (!isLargeText) const Expanded(child: _FactSkeleton()),
              ],
            ),
        ],
      ),
    );
  }
}

Widget _bar({required double width, required double height}) => Align(
  alignment: Alignment.centerLeft,
  child: FractionallySizedBox(
    widthFactor: width,
    child: SkeletonBox(height: height, borderRadius: 5),
  ),
);

class _FactSkeleton extends StatelessWidget {
  const _FactSkeleton();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      spacing: 11,
      children: [
        const SkeletonBox(width: 21, height: 21),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              _bar(width: 0.7, height: 11),
              _bar(width: 0.45, height: 9),
            ],
          ),
        ),
      ],
    ),
  );
}
