import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The darkened foot of a cover with one fact written on it, in one line.
class CoverFoot extends StatelessWidget {
  const CoverFoot({super.key, required this.child, required this.radius});

  static const TextStyle textStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    fontFeatures: AppTheme.tabularFigures,
  );

  /// Between the fact and the cover's edges.
  static const double _inset = 9;

  /// Ease-in-out alphas, so the scrim starts with no visible band.
  static const List<double> _curve = [
    0, 0.013, 0.049, 0.104, 0.175, 0.259, 0.352, 0.45, //
    0.55, 0.648, 0.741, 0.825, 0.896, 0.951, 0.987, 1,
  ];

  final Widget child;

  /// The cover's.
  final double radius;

  @override
  Widget build(BuildContext context) {
    const foot = AppTheme.amoledBlack;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [for (final a in _curve) foot.withValues(alpha: a * 0.94)],
          stops: [
            for (var i = 0; i < _curve.length; i++) i / (_curve.length - 1),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_inset, 38, _inset, _inset - 1),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: child,
        ),
      ),
    );
  }
}
