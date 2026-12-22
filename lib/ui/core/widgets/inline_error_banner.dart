import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Quiet strip with a short retry, shown above content that is still on
/// screen (a failed refresh), unlike the full `ErrorEmptyState`.
class InlineErrorBanner extends StatelessWidget {
  const InlineErrorBanner({
    super.key,
    required this.error,
    required this.onRetry,
    this.showsSaved = false,
  });

  final Object error;
  final VoidCallback onRetry;

  /// Whether what is below was loaded before: offline, the strip says so
  /// instead of asking to check the network.
  final bool showsSaved;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final isOffline =
        error is AniListException && error.code == AniListErrorCode.offline;
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 4),
      decoration: AppTheme.coverCardDecoration(),
      child: Row(
        children: [
          Icon(
            isOffline ? AppIcons.offline : AppIcons.error,
            size: 18,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                isOffline && showsSaved
                    ? context.l10n.offlineShowingSaved
                    : context.l10n.errorText(error),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(context.l10n.retryShort)),
        ],
      ),
    );
  }
}
