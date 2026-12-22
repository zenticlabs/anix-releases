import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:flutter/material.dart';

/// How a tab writes one title on its top picture: a [cover] larger than the
/// cards', then a label, the title and a [footer], all on one baseline.
class HighlightLockup extends StatelessWidget {
  const HighlightLockup({
    super.key,
    required this.cover,
    required this.label,
    required this.title,
    required this.footer,
    required this.onTap,
    this.onLongPress,
  });

  /// About how tall it is, for the picture behind it.
  static const double height = 208;

  static const Size coverSize = Size(110, 157);
  static const double bottomGap = 16;

  /// Takes [bottomGap] into its own height.
  final Widget cover;
  final String label;
  final String title;
  final Widget footer;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: height),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              cover,
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: bottomGap),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _Label(label),
                      const SizedBox(height: 3),
                      BalancedText(
                        title,
                        maxLines: 3,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      footer,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The few words over the title; new ones slide in.
class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: AppMotion.of(context, AppMotion.progress),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: const Interval(0.6, 1),
    layoutBuilder: (current, previous) => Stack(
      alignment: Alignment.bottomLeft,
      children: [...previous, ?current],
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween(begin: const Offset(0, 0.9), end: Offset.zero),
        ),
        child: child,
      ),
    ),
    child: Text(
      text.toUpperCase(),
      key: ValueKey(text),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

/// The first two [genres] on one line. A second one that doesn't fit is left
/// out instead of being cut.
class HighlightGenres extends StatelessWidget {
  const HighlightGenres(this.genres, {super.key});

  static const TextStyle textStyle = TextStyle(
    fontSize: 12,
    color: AppTheme.textSecondary,
    fontFeatures: AppTheme.tabularFigures,
  );

  final List<String> genres;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(16),
    // What doesn't fit wraps to a second line, out of sight.
    child: Wrap(
      clipBehavior: Clip.hardEdge,
      children: [
        for (final (i, genre) in genres.take(2).indexed)
          Text(
            i == 0 ? genre : ' • $genre',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
      ],
    ),
  );
}
