import 'package:flutter/widgets.dart';

/// The colors of the redesign ("Horizonte"), used by the pages that already
/// have it. They replace `AppTheme`'s greys once every page does.
abstract final class HorizonColors {
  static const Color page = Color(0xFF0C0D10);

  /// The sheet of the friends' lists.
  static const Color menu = Color(0xFF121318);
  static const Color panel = Color(0xFF191B20);

  /// Round buttons and capsules, and what is selected inside one.
  static const Color control = Color(0xFF1C1F26);
  static const Color controlSelected = Color(0xFF343842);

  /// A button on a [control].
  static const Color controlOn = Color(0xFF262A33);

  /// A small button that shows for a moment ("Undo").
  static const Color controlRaised = Color(0xFF23262E);

  static const Color text = Color(0xFFF7F8FB);
  static const Color textSoft = Color(0xFFA4A8B3);
  static const Color textDim = Color(0xFF7D818C);

  /// The dots between the parts of a line.
  static const Color separator = Color(0xFF6D717C);
  static const Color textFaint = Color(0xFF5C606B);

  static const Color accent = Color(0xFF71CAFF);

  /// The X of a finished title: Suri's earring.
  static const Color finish = Color(0xFFFFB02E);
  static const Color star = Color(0xFFF5A524);
}

/// The button that marks the next episode.
abstract final class HorizonStepColors {
  /// A little softer than a title.
  static const Color plus = Color(0xFFE4E6EC);

  /// The title's progress on its edge, at rest.
  static const Color progress = Color(0xFF666C7A);
}
