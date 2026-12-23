import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// A section's title and the space around it. With [onToggle], "See all (n)"
/// beside it opens the shortened list below.
class MediaDetailSectionHeader extends StatelessWidget {
  const MediaDetailSectionHeader({
    super.key,
    required this.title,
    required this.total,
    required this.expanded,
    this.onToggle,
  });

  final String title;
  final int total;
  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final toggle = onToggle;
    return Padding(
      // The 44 px tall button brings part of the space with it.
      padding: toggle == null
          ? const EdgeInsets.only(top: 22, bottom: 10)
          : const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(child: MediaDetailSectionTitle(title)),
          if (toggle != null)
            Semantics(
              expanded: expanded,
              child: TextButton(
                onPressed: toggle,
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.only(left: 12),
                ),
                child: Text(
                  expanded ? l10n.showLess : '${l10n.seeAll} ($total)',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
