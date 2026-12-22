import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A flat block for a profile section ([AppTheme.solidBlockDecoration]):
/// [header] (the section's title row) above [child], inside the block. A
/// Material inside keeps the ink of taps on its children visible over the
/// solid fill.
class SolidBlock extends StatelessWidget {
  const SolidBlock({
    super.key,
    required this.child,
    this.header,
    this.padding = const EdgeInsets.all(14),
    this.radius = 16,
  });

  final Widget child;
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final head = header;
    return DecoratedBox(
      decoration: AppTheme.solidBlockDecoration(radius: radius),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: padding,
          child: head == null
              ? child
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [head, const SizedBox(height: 10), child],
                ),
        ),
      ),
    );
  }
}
