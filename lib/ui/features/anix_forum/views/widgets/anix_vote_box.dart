import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// How many want a suggestion, before its row: tapping joins them.
class AniXVoteBox extends StatelessWidget {
  const AniXVoteBox({super.key, required this.thread, required this.onTap});

  final AniXThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = thread.isVoted ? scheme.onPrimary : AppTheme.textSecondary;
    return Semantics(
      button: true,
      selected: thread.isVoted,
      label: thread.type.tooLabel(context.l10n),
      child: Material(
        color: thread.isVoted ? scheme.primary : AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52, minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(AppIcons.arrowUp, size: 15, color: color),
                  const SizedBox(height: 2),
                  Text(
                    '${thread.votes}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: color,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
