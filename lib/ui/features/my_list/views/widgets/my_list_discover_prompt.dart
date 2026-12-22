import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// Card under a short list: Suri points to Explore so the screen isn't left
/// mostly empty.
class MyListDiscoverPrompt extends StatelessWidget {
  const MyListDiscoverPrompt({super.key, required this.onOpenExplore});

  final VoidCallback onOpenExplore;

  /// Lists up to this many titles get the prompt.
  static const maxEntries = 3;

  /// The prompt for an unfiltered list of [entryCount] titles, or null when
  /// the list is long enough, filtered, or Explore can't be opened.
  static MyListDiscoverPrompt? maybe({
    required VoidCallback? onOpenExplore,
    required int entryCount,
    required bool isFiltering,
  }) {
    if (onOpenExplore == null || isFiltering || entryCount > maxEntries) {
      return null;
    }
    return MyListDiscoverPrompt(onOpenExplore: onOpenExplore);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SolidBlock(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(4, 12, 14, 12),
      child: Row(
        children: [
          const SuriIllustration(pose: SuriPose.notebook, size: 92),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.myListShortTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.myListShortMessage,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.35,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.tonal(
                  onPressed: onOpenExplore,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    foregroundColor: scheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(context.l10n.goToExplore),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
