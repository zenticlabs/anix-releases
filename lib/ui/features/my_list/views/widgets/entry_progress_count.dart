import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:flutter/material.dart';

/// "4 / 13", with the part already watched standing out; a new number slides in
/// from below. Needs room for its full width.
class EntryProgressCount extends StatelessWidget {
  const EntryProgressCount({super.key, required this.entry});

  final MediaListEntry entry;

  @override
  Widget build(BuildContext context) {
    final text = entryProgressNumbers(context.l10n, entry);
    final rest = text.indexOf(' / ');
    final head = rest < 0 ? text : text.substring(0, rest);
    final tail = text.substring(head.length);
    // The length of a planned title isn't progress.
    final isProgress = entry.progress > 0 || rest >= 0;
    final headStyle = TextStyle(
      fontSize: 28,
      fontWeight: isProgress ? FontWeight.w700 : FontWeight.w600,
      color: isProgress ? AppTheme.textPrimary : AppTheme.textSecondary,
      fontFeatures: AppTheme.tabularFigures,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        ClipRect(
          child: AnimatedSwitcher(
            duration: AppMotion.of(context, AppMotion.progress),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: const Interval(0.6, 1),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(0, 0.9), end: Offset.zero),
                ),
                child: child,
              ),
            ),
            child: Text(
              head,
              key: ValueKey(head),
              maxLines: 1,
              style: headStyle,
            ),
          ),
        ),
        if (tail.isNotEmpty)
          Text(
            tail,
            maxLines: 1,
            style: headStyle.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
      ],
    );
  }
}
