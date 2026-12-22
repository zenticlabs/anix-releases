import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:flutter/material.dart';

/// "4 / 13", with the part already watched standing out.
class EntryProgressCount extends StatelessWidget {
  const EntryProgressCount({
    super.key,
    required this.entry,
    this.isShort = false,
    this.fontSize = 13,
    this.rolls = false,
  });

  final MediaListEntry entry;

  /// Only the two numbers, without the volumes.
  final bool isShort;
  final double fontSize;

  /// A new number slides in from below; needs room for its full width.
  final bool rolls;

  @override
  Widget build(BuildContext context) {
    final media = entry.media;
    final total = media.totalUnits;
    final text = isShort
        ? entryProgressNumbers(context.l10n, entry)
        : buildEntryProgressText(
            context.l10n,
            entry,
            media,
            total,
            entry.status == MediaListStatus.planning,
            entry.status == MediaListStatus.completed,
          );
    final rest = text.indexOf(RegExp(' / | • '));
    final head = rest < 0 ? text : text.substring(0, rest);
    // The length of a planned title isn't progress.
    final isProgress = entry.progress > 0 || rest >= 0;
    final headStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: isProgress ? FontWeight.w700 : FontWeight.w600,
      color: isProgress ? AppTheme.textPrimary : AppTheme.textSecondary,
      fontFeatures: AppTheme.tabularFigures,
    );
    final restStyle = headStyle.copyWith(
      fontWeight: FontWeight.w600,
      color: AppTheme.textSecondary,
    );
    final tail = text.substring(head.length);
    if (rolls) {
      return Row(
        mainAxisSize: MainAxisSize.min,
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
          if (tail.isNotEmpty) Text(tail, maxLines: 1, style: restStyle),
        ],
      );
    }
    return Text.rich(
      TextSpan(
        text: head,
        style: headStyle,
        children: [TextSpan(text: tail, style: restStyle)],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
