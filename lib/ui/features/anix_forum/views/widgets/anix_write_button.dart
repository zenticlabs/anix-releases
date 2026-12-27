import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// [text] with the round button that writes to AniX at its end.
class AniXWriteLine extends StatelessWidget {
  const AniXWriteLine({
    super.key,
    required this.text,
    required this.label,
    required this.onWrite,
  });

  final String text;

  /// On the button.
  final String label;

  /// Null leaves the button out.
  final VoidCallback? onWrite;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ),
        if (onWrite != null) ...[
          const SizedBox(width: 12),
          OutlinedButton.icon(
            onPressed: onWrite,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(44, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppTheme.borderSubtle),
              foregroundColor: AppTheme.textReading,
              textStyle: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            icon: const Icon(AppIcons.edit, size: 16),
            label: Text(label),
          ),
        ],
      ],
    ),
  );
}
