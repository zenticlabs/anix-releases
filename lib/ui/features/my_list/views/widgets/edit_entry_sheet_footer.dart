import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:flutter/material.dart';

/// Bottom of the entry editor: why the last save failed, then the buttons to
/// take the title off the list (not while it [isNew]) and to save.
class EditEntrySheetFooter extends StatelessWidget {
  const EditEntrySheetFooter({
    super.key,
    required this.isNew,
    required this.isSaving,
    required this.error,
    required this.onDelete,
    required this.onSave,
  });

  final bool isNew;
  final bool isSaving;
  final Object? error;
  final VoidCallback onDelete;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error case final error?)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
            ),
            child: Text(
              l10n.errorText(error),
              style: TextStyle(fontSize: 12, color: scheme.error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          child: Row(
            children: [
              if (!isNew) ...[
                IconButton.outlined(
                  onPressed: isSaving ? null : onDelete,
                  icon: Icon(AppIcons.delete, color: scheme.error),
                  tooltip: l10n.removeFromList,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: FilledButton(
                  onPressed: isSaving ? null : onSave,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSaving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          isNew ? l10n.addToList : l10n.saveChanges,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
