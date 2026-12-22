import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/flat_chip_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';

/// Frame shared by the filter sheets: drag handle, title row with "Clear"
/// and close, a scrolling body and a pinned apply button that never
/// scrolls away.
class FilterSheetScaffold extends StatelessWidget {
  const FilterSheetScaffold({
    super.key,
    required this.title,
    required this.applyLabel,
    required this.onApply,
    required this.children,
    this.onClear,
  });

  final String title;
  final String applyLabel;
  final VoidCallback onApply;

  /// Null hides the "Clear" button (nothing to clear).
  final VoidCallback? onClear;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.84;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (onClear != null)
                    TextButton(
                      onPressed: onClear,
                      child: Text(context.l10n.clear),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(AppIcons.close, color: AppTheme.textMuted),
                    tooltip: context.l10n.close,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: FlatChipTheme(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onApply,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    applyLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
