import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:flutter/material.dart';

/// Over the list being watched: some [entries] (not empty) have every episode
/// marked. A row like the others, which completes them.
class MyListFinishedRow extends StatelessWidget {
  const MyListFinishedRow({
    super.key,
    required this.entries,
    required this.isBusy,
    required this.onComplete,
    required this.onDismiss,
  });

  final List<MediaListEntry> entries;

  /// The titles are being saved.
  final bool isBusy;
  final VoidCallback onComplete;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = entries.length;
    final status = MediaListStatus.current.labelFor(
      l10n,
      entries.first.media.type,
    );
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 26),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              enabled: !isBusy,
              child: MyListPress(
                isEnabled: !isBusy,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: isBusy ? null : onComplete,
                  child: Row(
                    children: [
                      ExcludeSemantics(child: _covers(context)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.finishedLeftTitle(count),
                              style: MyListRow.nameStyle,
                            ),
                            const SizedBox(height: 4.6),
                            Text(
                              l10n.finishedLeftMessage(count, status),
                              style: MyListRowLine.style,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              l10n.finishedLeftAction(count),
                              style: MyListRowLine.style.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isBusy
                                    ? HorizonColors.textFaint
                                    : HorizonColors.accent,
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
          Padding(
            padding: const EdgeInsets.only(left: 6, right: 18),
            child: IconButton(
              onPressed: isBusy ? null : onDismiss,
              tooltip: l10n.close,
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
              padding: EdgeInsets.zero,
              icon: const Icon(
                AppIcons.close,
                size: 20,
                color: HorizonColors.textDim,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Up to three covers, the first in front, as wide as a row's.
  Widget _covers(BuildContext context) {
    const step = 9.0;
    final shown = entries.take(3).toList();
    final width = MyListRow.cover.width - step * (shown.length - 1);
    final height = width / MyListRow.cover.width * MyListRow.cover.height;
    return SizedBox(
      width: MyListRow.cover.width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final (i, entry) in shown.indexed.toList().reversed)
            Positioned(
              left: step * i,
              top: 0,
              child: DecoratedBox(
                // Parts each cover from the one behind it.
                position: DecorationPosition.foreground,
                decoration: ShapeDecoration(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(MyListRow.coverRadius),
                    side: shown.length == 1
                        ? BorderSide.none
                        : const BorderSide(
                            color: HorizonColors.page,
                            width: 2,
                            strokeAlign: BorderSide.strokeAlignOutside,
                          ),
                  ),
                ),
                child: MediaCover(
                  imageUrl: entry.media.bestCover,
                  coverColorHex: entry.media.coverColorHex,
                  width: width,
                  height: height,
                  borderRadius: MyListRow.coverRadius,
                  hero: false,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
