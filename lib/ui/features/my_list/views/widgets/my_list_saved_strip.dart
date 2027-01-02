import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_failed.dart';
import 'package:flutter/material.dart';

/// Under the tabs while the titles shown are the saved ones: what went wrong
/// and a way to try again. Without an [error] it is trying.
class MyListSavedStrip extends StatelessWidget {
  const MyListSavedStrip({
    super.key,
    required this.error,
    required this.onRetry,
  });

  final Object? error;
  final VoidCallback onRetry;

  static const _style = TextStyle(
    fontSize: 13.5,
    height: 1.3,
    letterSpacing: 0,
    color: HorizonColors.textSoft,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = this.error;
    final isOffline = error != null && MyListFailed.isOffline(error);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Row(
          children: [
            Icon(
              isOffline ? AppIcons.offline : AppIcons.sync,
              size: 18,
              color: HorizonColors.textSoft,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                // Large type, in more than one line, keeps off the tabs.
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    error == null
                        ? l10n.stateUpdating
                        : isOffline
                        ? l10n.offlineShowingSaved
                        : MyListFailed.isDown(error)
                        ? l10n.stateAniListDown
                        : l10n.errorText(error),
                    style: _style,
                  ),
                ),
              ),
            ),
            if (error != null)
              TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: HorizonColors.accent,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.retryShort,
                  style: const TextStyle(
                    fontSize: 13.5,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
