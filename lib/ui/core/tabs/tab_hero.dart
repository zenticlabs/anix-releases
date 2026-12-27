import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The top of a main tab, like the Profile's: a [picture], then
/// [leading] over its foot beside a large [title] and one [line] below it.
class TabHero extends StatelessWidget {
  const TabHero({
    super.key,
    required this.picture,
    required this.leading,
    required this.title,
    this.titles,
    required this.line,
  });

  final Widget? picture;
  final Widget leading;
  final String title;

  /// In place of [title], when the tab has more than one page (`TabTitles`).
  final Widget? titles;
  final Widget line;

  static const TextStyle lineStyle = TextStyle(
    fontSize: 13.5,
    color: AppTheme.textSecondary,
  );

  static const double _belowPicture = 36;

  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + 162 + _belowPicture;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      if (picture != null)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          bottom: _belowPicture,
          child: TabPart(TabPartKind.picture, child: picture!),
        ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 0,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            TabPart(TabPartKind.cover, child: leading),
            const SizedBox(width: 14),
            Expanded(
              child: TabPart(
                TabPartKind.text,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    titles ??
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 26,
                            height: 1.14,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                    const SizedBox(height: 2),
                    line,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// The line of a [TabHero] that is only text.
class TabHeroLine extends StatelessWidget {
  const TabHeroLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TabHero.lineStyle,
  );
}
