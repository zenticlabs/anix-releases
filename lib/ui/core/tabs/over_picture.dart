import 'package:flutter/widgets.dart';

/// The header buttons below it lie on a picture.
class OverPicture extends InheritedWidget {
  const OverPicture({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OverPicture>() != null;

  @override
  bool updateShouldNotify(OverPicture old) => false;
}
