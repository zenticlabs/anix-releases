import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The title of what else there is of a series, under its seasons, with the
/// "See all" that opens and closes it.
class SeriesExtrasHeader extends StatelessWidget {
  const SeriesExtrasHeader({
    super.key,
    required this.count,
    required this.isOpen,
    required this.onToggle,
  });

  final int count;
  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(l10n.seriesExtras, style: AppTheme.sectionTitleStyle),
          ),
          Semantics(
            expanded: isOpen,
            child: TextButton(
              onPressed: () {
                HapticFeedback.selectionClick();
                onToggle();
              },
              style: TextButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.only(left: 12),
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.slide),
                layoutBuilder: (current, previous) => Stack(
                  alignment: Alignment.centerRight,
                  children: [...previous, ?current],
                ),
                child: Text(
                  isOpen ? l10n.seeLess : '${l10n.seeAll} ($count)',
                  key: ValueKey(isOpen),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
