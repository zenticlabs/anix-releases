import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_state.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// A question or criticism in a list, with what AniX answered.
class AniXAnsweredCard extends StatelessWidget {
  const AniXAnsweredCard({
    super.key,
    required this.thread,
    required this.onTap,
  });

  final AniXThread thread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final by = [
      thread.author.name,
      forumDate(context.l10n, thread.createdAt),
    ].where((text) => text.isNotEmpty).join(', ');
    return Material(
      color: AppTheme.surfaceElevated,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                thread.title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              if (thread.answerText.isEmpty)
                AniXState.of(context, thread)
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AniXLogo(size: 20),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        thread.answerText,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppTheme.textReading,
                        ),
                      ),
                    ),
                  ],
                ),
              if (by.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  by,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textMuted,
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
