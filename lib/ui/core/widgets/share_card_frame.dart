import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Lays a shared picture out at its own [size] and scales it to the room it
/// gets. [boundaryKey] is on the full-size picture, to capture it.
class ShareCardFrame extends StatelessWidget {
  const ShareCardFrame({
    super.key,
    required this.size,
    required this.label,
    required this.child,
    this.boundaryKey,
  });

  final Size size;

  /// What the picture says, for screen readers.
  final String label;
  final Widget child;
  final GlobalKey? boundaryKey;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    excludeSemantics: true,
    child: AspectRatio(
      aspectRatio: size.aspectRatio,
      child: FittedBox(
        child: RepaintBoundary(
          key: boundaryKey,
          child: SizedBox.fromSize(
            size: size,
            // A picture: the phone's text size does not change it.
            child: MediaQuery.withNoTextScaling(
              child: DefaultTextStyle(
                style: const TextStyle(fontFamily: AppTheme.fontFamily),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
