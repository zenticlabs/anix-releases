import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Replaces the Feed header while own activities are selected for deletion.
class FeedSelectionBar extends StatelessWidget {
  const FeedSelectionBar({
    super.key,
    required this.count,
    required this.isDeleting,
    required this.onCancel,
    required this.onDelete,
  });

  final int count;
  final bool isDeleting;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 12, 10),
      constraints: const BoxConstraints(minHeight: 70),
      child: Row(
        children: [
          IconButton(
            onPressed: isDeleting ? null : onCancel,
            icon: const Icon(AppIcons.close),
            tooltip: context.l10n.cancelSelection,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              count == 1
                  ? context.l10n.oneSelected
                  : context.l10n.selectedCount(count),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: isDeleting ? null : onDelete,
            icon: isDeleting
                ? const SizedBox(
                    width: 15,
                    height: 15,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(AppIcons.delete, size: 18, color: scheme.error),
            label: Text(
              context.l10n.delete,
              style: TextStyle(
                color: scheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
