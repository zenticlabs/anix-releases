import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_number_input_dialog.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Something counted in a title's sheet: how many, out of how many, and the
/// buttons for one less and one more. A tap on the number types it.
class TitleCountBlock extends StatelessWidget {
  const TitleCountBlock({
    super.key,
    required this.value,
    required this.meaning,
    required this.onChanged,
    required this.dialogTitle,
    this.total,
    this.max = 9999,
    this.step = 1,
    this.isDecimal = false,
    this.label,
  });

  final double value;

  /// What is told under it.
  final String meaning;
  final ValueChanged<double> onChanged;
  final String dialogTitle;

  /// Shown beside the number, when known.
  final int? total;
  final double max;
  final double step;
  final bool isDecimal;

  /// In place of the number itself.
  final String? label;

  void _nudge(double by) {
    unawaited(HapticFeedback.selectionClick());
    onChanged(((value + by) * 10).round() / 10);
  }

  Future<void> _type(BuildContext context) async {
    final typed = await showDialog<num>(
      context: context,
      builder: (_) => EntryNumberInputDialog(
        title: dialogTitle,
        initialValue: value,
        max: max,
        decimal: isDecimal,
      ),
    );
    if (typed != null) onChanged(typed.toDouble());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TitleSheetBlock(
      value: Text.rich(
        TextSpan(
          text: label ?? '${value.round()}',
          children: [
            if (total != null)
              TextSpan(
                text: '  / $total',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: HorizonColors.textSoft,
                ),
              ),
          ],
        ),
        style: titleSheetNumber,
      ),
      meaning: meaning,
      onTapValue: () => _type(context),
      control: Row(
        spacing: 8,
        children: [
          _button(
            AppIcons.minus,
            l10n.decrease,
            value > 0 ? () => _nudge(-step) : null,
          ),
          _button(
            AppIcons.add,
            l10n.increase,
            value < max ? () => _nudge(step) : null,
          ),
        ],
      ),
    );
  }

  Widget _button(IconData icon, String tooltip, VoidCallback? onPressed) =>
      IconButton(
        onPressed: onPressed,
        tooltip: '$tooltip: $meaning',
        style: IconButton.styleFrom(
          fixedSize: const Size.square(48),
          backgroundColor: HorizonColors.controlOn,
          disabledBackgroundColor: HorizonColors.controlOn.withValues(
            alpha: 0.5,
          ),
          foregroundColor: HorizonColors.text,
          disabledForegroundColor: HorizonColors.textFaint,
          shape: const CircleBorder(),
        ),
        icon: Icon(icon, size: 20),
      );
}
