import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:flutter/material.dart';

/// `−  value  +` inside an [LabeledField]. Tapping the value lets the user
/// type it ([onTapValue]); a null step callback disables that button.
class EntryStepperField extends StatelessWidget {
  const EntryStepperField({
    super.key,
    required this.label,
    required this.value,
    this.onDecrement,
    this.onIncrement,
    this.onTapValue,
  });

  final String label;

  /// Usually a [Text]; scaled down to fit the half-width box.
  final Widget value;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final VoidCallback? onTapValue;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label: label,
      child: Row(
        children: [
          IconButton(
            onPressed: onDecrement,
            icon: const Icon(AppIcons.minus, size: 20),
            tooltip: context.l10n.decrease,
          ),
          Expanded(
            child: InkWell(
              onTap: onTapValue,
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: LabeledField.boxHeight,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: DefaultTextStyle.merge(
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                      child: value,
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onIncrement,
            icon: const Icon(AppIcons.add, size: 20),
            tooltip: context.l10n.increase,
          ),
        ],
      ),
    );
  }
}
