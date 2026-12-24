import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// A section's title and the space around it. With [onOpen], an arrow at the
/// end (after [count], when given) leads to all it has.
class MediaDetailSectionHeader extends StatelessWidget {
  const MediaDetailSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.onOpen,
    this.isFirst = false,
  });

  final String title;
  final int? count;
  final VoidCallback? onOpen;

  /// Whether it opens its tab: the tabs above already keep their distance.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final open = onOpen;
    final hasEnd = open != null;
    return Padding(
      // The 44 px tall end brings part of the space with it.
      padding: !hasEnd
          ? EdgeInsets.only(top: isFirst ? 12 : 22, bottom: 10)
          : EdgeInsets.only(top: isFirst ? 0 : 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: !hasEnd ? 0 : 44),
        child: Row(
          children: [
            Expanded(child: MediaDetailSectionTitle(title)),
            if (open != null) _arrow(context, open),
          ],
        ),
      ),
    );
  }

  Widget _arrow(BuildContext context, VoidCallback open) => Semantics(
    label: context.l10n.seeAllOf(title),
    button: true,
    excludeSemantics: true,
    onTap: open,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: open,
      // 30 px tall to the eye, round without a count; 44 to the finger.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Align(
          alignment: Alignment.centerRight,
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
            padding: count == null
                ? EdgeInsets.zero
                : const EdgeInsets.only(left: 12, right: 7),
            decoration: const ShapeDecoration(
              color: AppTheme.surfaceCard,
              shape: StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 3,
              children: [
                if (count case final count?)
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                const Icon(
                  AppIcons.chevronRight,
                  size: 16,
                  color: AppTheme.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
