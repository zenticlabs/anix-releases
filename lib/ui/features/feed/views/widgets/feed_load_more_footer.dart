import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/material.dart';

/// Under the activity list: loads the next page when scrolling did not (after
/// an error, or while the request quota is short), with its last error.
class FeedLoadMoreFooter extends StatelessWidget {
  const FeedLoadMoreFooter({
    super.key,
    required this.isLoadingMore,
    required this.error,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final String? error;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final error = this.error;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null) ...[
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: scheme.error),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton.tonal(
            onPressed: isLoadingMore ? null : onLoadMore,
            child: isLoadingMore
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    error != null
                        ? context.l10n.tryLoadMore
                        : context.l10n.loadMore,
                  ),
          ),
        ],
      ),
    );
  }
}
