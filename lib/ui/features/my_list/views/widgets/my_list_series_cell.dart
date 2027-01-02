import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_cell_fact.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_series_opening.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The completed titles of a series in one cover of the grid. A tap opens all
/// of its titles under its line ([MyListSeriesOpening]).
class MyListSeriesCell extends StatelessWidget {
  const MyListSeriesCell({
    super.key,
    required this.group,
    required this.link,
    required this.isOpen,
    required this.onToggle,
  });

  final SeriesGroup group;
  final SeriesLink link;
  final bool isOpen;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) => SeriesSpots(
    cardRadius: MyListGridLook.radius,
    child: MyListPress(
      child: Semantics(
        button: true,
        expanded: isOpen,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            onToggle(!isOpen);
          },
          child: ValueListenableBuilder(
            valueListenable: link.opening,
            builder: (context, opening, _) => MyListCell(
              name: group.title.userPreferred,
              cover: MyListSeriesCover(
                group: group,
                link: link,
                isOut: isOpen || !opening.isClosed,
                radius: MyListGridLook.radius,
              ),
              fact: MyListCellFact(
                entry: group.asEntry,
                none: seriesCountText(context.l10n, group),
              ),
              foot: IgnorePointer(
                child: Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 5, bottom: 5),
                    child: Transform.rotate(
                      angle: math.pi * opening.turn,
                      child: const MyListIcon(
                        MyListGlyph.down,
                        size: 22,
                        color: HorizonColors.text,
                        line: 1.6,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
