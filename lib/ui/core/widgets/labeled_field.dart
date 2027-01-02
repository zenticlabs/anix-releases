import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A labelled, flat input box (entry editor, filter sheets): small label
/// above a filled box with no border or glass, so forms read plainly.
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  /// Height of the filled box (two steppers side by side line up).
  static const double boxHeight = 52;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        Material(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: boxHeight),
            child: child,
          ),
        ),
      ],
    );
  }
}

/// A [LabeledField] with the picked [value], which a tap changes.
class PickField extends StatelessWidget {
  const PickField({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.icon = AppIcons.chevronDown,
    this.fontFeatures,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final IconData icon;
  final List<FontFeature>? fontFeatures;

  @override
  Widget build(BuildContext context) => LabeledField(
    label: label,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: LabeledField.boxHeight,
        child: Padding(
          padding: const EdgeInsets.only(left: 14, right: 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    fontFeatures: fontFeatures,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: AppTheme.textSecondary),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Two [LabeledField]s side by side; a null [right] leaves its half empty
/// so a lone field keeps the grid's width.
class LabeledFieldRow extends StatelessWidget {
  const LabeledFieldRow({super.key, required this.left, this.right});

  final Widget left;
  final Widget? right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right ?? const SizedBox.shrink()),
      ],
    );
  }
}
