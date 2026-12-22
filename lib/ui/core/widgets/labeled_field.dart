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
