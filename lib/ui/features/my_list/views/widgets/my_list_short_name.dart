import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A title's name in one line. One that is too long loses whole words from its
/// middle, never the season at its end.
class MyListShortName extends StatelessWidget {
  const MyListShortName(this.name, {super.key, required this.style});

  final String name;
  final TextStyle style;

  static final _season = RegExp(
    r' (?:(?:\d+(?:st|nd|rd|th) |The Final )?Season(?: \d+)?|Part \d+|[IVX]+|\d+)$',
  );
  static final _loose = RegExp(r'[:,\-–]$');

  /// The longest form of [name] that [fits]; its first word and its end when
  /// none does.
  static String cut(String name, bool Function(String text) fits) {
    if (fits(name)) return name;
    final at = _season.firstMatch(name)?.start ?? name.length;
    final end = name.substring(at);
    final words = name.substring(0, at).split(' ');
    while (words.length > 1) {
      words.removeLast();
      final short = '${words.join(' ').replaceFirst(_loose, '')}…$end';
      if (fits(short) || words.length == 1) return short;
    }
    return name;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final painter = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      );
      final text = cut(name, (text) {
        painter
          ..text = TextSpan(
            text: text,
            style: style.copyWith(fontFamily: AppTheme.fontFamily),
          )
          ..layout();
        return painter.width <= constraints.maxWidth;
      });
      painter.dispose();
      return Text(
        text,
        semanticsLabel: name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    },
  );
}
