import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_state.dart';
import 'package:flutter/material.dart';

/// A thread in a list: its title and state, with [detail] beside the state or
/// [kind] above it, and [leading] such as its votes.
class AniXThreadRow extends StatelessWidget {
  const AniXThreadRow({
    super.key,
    required this.thread,
    required this.onTap,
    this.detail = '',
    this.kind = '',
    this.leading,
    this.newLabel,
  });

  final AniXThread thread;
  final VoidCallback onTap;
  final String detail;
  final String kind;
  final Widget? leading;

  /// Read for the dot of what its author hasn't seen; null shows no dot.
  final String? newLabel;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            if (leading case final leading?) ...[
              leading,
              const SizedBox(width: 13),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    thread.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (kind.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      kind,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: 5),
                  AniXState.of(context, thread, detail: detail),
                ],
              ),
            ),
            if (newLabel case final label?)
              Semantics(
                label: label,
                child: Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.only(left: 12, right: 4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
