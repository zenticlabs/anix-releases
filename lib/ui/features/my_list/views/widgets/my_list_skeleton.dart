import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:flutter/material.dart';

/// The shape of the list's rows while they load, each where its
/// title will be.
class MyListSkeleton extends StatelessWidget {
  const MyListSkeleton({super.key, this.layout = ListViewMode.list});

  final ListViewMode layout;

  static const _widths = [
    (0.70, 0.52),
    (0.58, 0.44),
    (0.74, 0.48),
    (0.50, 0.56),
    (0.66, 0.42),
    (0.60, 0.50),
  ];

  @override
  Widget build(BuildContext context) => SkeletonScope(
    colors: (
      base: HorizonColors.control,
      highlight: Color.lerp(HorizonColors.control, HorizonColors.page, 0.3)!,
    ),
    child: ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        const SizedBox(
          height: 44,
          child: Align(
            alignment: Alignment.centerLeft,
            child: SkeletonBox(width: 112, height: 9, borderRadius: 4),
          ),
        ),
        for (final (i, widths) in _widths.indexed)
          if (layout.hasCards || i == 0)
            _row(widths, isLarge: i == 0 && layout != ListViewMode.compact),
        if (!layout.hasCards)
          for (var i = 0; i < 3; i++) _covers(context),
      ],
    ),
  );

  Widget _row((double, double) widths, {required bool isLarge}) {
    final cover = isLarge ? MyListRow.largeCover : layout.rowCover;
    return Padding(
      padding: EdgeInsets.only(bottom: isLarge ? 26 : layout.rowGap),
      child: Row(
        children: [
          SkeletonBox(
            width: cover.width,
            height: cover.height,
            borderRadius: isLarge ? 14 : layout.rowCoverRadius,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bar(widths.$1, 15),
                const SizedBox(height: 10),
                _bar(widths.$2, 11),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _covers(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cover = MyListGridLook.widthOf(width);
    return Padding(
      padding: const EdgeInsets.only(bottom: 60),
      child: Row(
        spacing: MyListGridLook.between,
        children: [
          for (var i = 0; i < MyListGridLook.columnsOf(width); i++)
            SkeletonBox(
              width: cover,
              height: MyListGridLook.heightOf(cover),
              borderRadius: MyListGridLook.radius,
            ),
        ],
      ),
    );
  }

  Widget _bar(double width, double height) => FractionallySizedBox(
    widthFactor: width,
    child: SkeletonBox(height: height, borderRadius: 5),
  );
}
