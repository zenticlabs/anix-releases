import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:flutter/material.dart';

/// What a title is about or who made it, in a small pill that opens the
/// other titles like it.
class MediaDetailPill extends StatelessWidget {
  const MediaDetailPill({
    super.key,
    required this.label,
    required this.onTap,
    this.note,
    this.tint,
    this.semanticLabel,
    this.color = AppTheme.surfaceElevated,
  });

  static const double _sidePadding = 12;

  /// Between two pills of a row.
  static const double spacing = 8;

  final String label;
  final String? note;

  /// Colors the ones that matter most.
  final Color? tint;
  final String? semanticLabel;

  /// Its fill, apart from what is behind it.
  final Color color;
  final VoidCallback onTap;

  TextSpan get _text => TextSpan(
    text: label,
    style: const TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: AppTheme.textPrimary,
    ),
    children: [
      if (note != null)
        TextSpan(
          text: '  $note',
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
    ],
  );

  double widthIn(BuildContext context) =>
      spanWidth(context, _text) + 2 * _sidePadding;

  @override
  Widget build(BuildContext context) {
    final tint = this.tint;
    // The pill is 34 px tall; the space between rows answers to taps too.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      excludeFromSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Material(
            color: tint == null
                ? color
                : Color.alphaBlend(tint.withValues(alpha: 0.16), color),
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _sidePadding,
                  vertical: 8,
                ),
                child: Text.rich(_text, semanticsLabel: semanticLabel),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
