import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/pick_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One choice of a [ChoiceField].
typedef ChoiceOption<T> = ({T value, String label});

/// The [ChoiceField] sheet on its own, for a row that shows its value
/// elsewhere (a settings row): the picked value, or null when dismissed.
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required T value,
  required List<ChoiceOption<T>> options,
}) async {
  final picked = await showModalBottomSheet<ChoiceOption<T>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) =>
        _ChoiceSheet<T>(title: title, value: value, options: options),
  );
  return picked?.value;
}

/// A single choice as a flat [LabeledField]. With two options a tap flips
/// between them; with more it opens a [PickSheetFrame] of rows (a search
/// box when the list is long), and a tap picks and closes.
class ChoiceField<T> extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.leading,
  });

  final String label;
  final T value;
  final List<ChoiceOption<T>> options;
  final ValueChanged<T> onChanged;

  /// Optional icon before the value (e.g. a sort direction arrow).
  final Widget? leading;

  bool get _isToggle => options.length == 2;

  Future<void> _open(BuildContext context) async {
    if (_isToggle) {
      onChanged(options.firstWhere((o) => o.value != value).value);
      return;
    }
    final picked = await showChoiceSheet<T>(
      context,
      title: label,
      value: value,
      options: options,
    );
    if (picked != null && picked != value) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = options
        .where((o) => o.value == value)
        .map((o) => o.label)
        .firstOrNull;
    return LabeledField(
      label: label,
      child: InkWell(
        onTap: () => _open(context),
        child: SizedBox(
          height: LabeledField.boxHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 8)],
                Expanded(
                  child: Text(
                    current ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Icon(
                  _isToggle ? AppIcons.swap : AppIcons.chevronDown,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceSheet<T> extends StatefulWidget {
  const _ChoiceSheet({
    required this.title,
    required this.value,
    required this.options,
  });

  final String title;
  final T value;
  final List<ChoiceOption<T>> options;

  @override
  State<_ChoiceSheet<T>> createState() => _ChoiceSheetState<T>();
}

class _ChoiceSheetState<T> extends State<_ChoiceSheet<T>> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final o in widget.options)
        if (query.isEmpty || o.label.toLowerCase().contains(query)) o,
    ];
    return PickSheetFrame(
      title: widget.title,
      onSearch: widget.options.length >= PickSheetFrame.searchFrom
          ? (text) => setState(() => _query = text)
          : null,
      searchHint: context.l10n.search,
      itemCount: shown.length,
      initialIndex: shown.indexWhere((o) => o.value == widget.value),
      itemBuilder: (context, i) => PickRow(
        label: shown[i].label,
        mark: shown[i].value == widget.value ? PickMark.picked : PickMark.none,
        onTap: () {
          HapticFeedback.selectionClick();
          Navigator.of(context).pop(shown[i]);
        },
      ),
    );
  }
}
