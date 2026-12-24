import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Comments or likes of a feed activity: the icon, with its number only when
/// there is one to show. Not tappable without [onTap].
class FeedAction extends StatelessWidget {
  const FeedAction({
    super.key,
    required this.icon,
    required this.count,
    this.color = AppTheme.textSecondary,
    this.onTap,
    this.alignment = MainAxisAlignment.center,
  });

  final IconData icon;
  final int count;
  final Color color;
  final VoidCallback? onTap;

  /// Where the icon sits when it is narrower than what a finger needs.
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: alignment,
            children: [
              Icon(icon, size: 17, color: color),
              if (count > 0) ...[
                const SizedBox(width: 4),
                Text(
                  NumberFormat.decimalPattern(
                    context.l10n.localeName,
                  ).format(count),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
