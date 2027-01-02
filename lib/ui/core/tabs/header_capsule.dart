import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// One solid capsule around the buttons of a tab's header, which draw no
/// circle of their own inside it.
class HeaderCapsule extends StatelessWidget {
  const HeaderCapsule({super.key, required this.children});

  final List<Widget> children;

  static bool isAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InCapsule>() != null;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 4),
    child: Material(
      color: AppTheme.surfaceCard,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _InCapsule(
          child: Row(mainAxisSize: MainAxisSize.min, children: children),
        ),
      ),
    ),
  );
}

class _InCapsule extends InheritedWidget {
  const _InCapsule({required super.child});

  @override
  bool updateShouldNotify(_InCapsule old) => false;
}
