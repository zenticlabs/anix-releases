import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_option_row.dart';
import 'package:flutter/material.dart';

/// One line of [showAniXOptions].
typedef AniXOption<T> = ({T value, IconData? icon, String label, String hint});

/// A sheet of [options]; the one tapped, or null when dismissed. With a
/// [confirmLabel] tapping only marks one and the button picks it.
Future<T?> showAniXOptions<T>(
  BuildContext context, {
  String title = '',
  required List<AniXOption<T>> options,
  T? selected,
  String? confirmLabel,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _OptionsSheet<T>(
    title: title,
    options: options,
    selected: selected,
    confirmLabel: confirmLabel,
  ),
);

class _OptionsSheet<T> extends StatefulWidget {
  const _OptionsSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.confirmLabel,
  });

  final String title;
  final List<AniXOption<T>> options;
  final T? selected;
  final String? confirmLabel;

  @override
  State<_OptionsSheet<T>> createState() => _OptionsSheetState<T>();
}

class _OptionsSheetState<T> extends State<_OptionsSheet<T>> {
  late T? _selected = widget.selected;

  void _tap(T value) {
    if (widget.confirmLabel == null) {
      Navigator.of(context).pop(value);
    } else {
      setState(() => _selected = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final confirmLabel = widget.confirmLabel;
    final selected = _selected;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 12),
            if (widget.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
                child: Text(widget.title, style: AppTheme.sectionTitleStyle),
              ),
            for (final option in widget.options)
              AniXOptionRow(
                label: option.label,
                hint: option.hint,
                icon: option.icon,
                isSelected: option.value == _selected,
                onTap: () => _tap(option.value),
              ),
            if (confirmLabel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
                child: FilledButton(
                  onPressed: selected == null
                      ? null
                      : () => Navigator.of(context).pop(selected),
                  child: Text(confirmLabel),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
