import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A plus inside a ring that fills with the [progress]; a check when [isDone].
class EntryProgressRing extends StatelessWidget {
  const EntryProgressRing({
    super.key,
    required this.progress,
    this.isDone = false,
    this.isLarge = false,
  });

  final double progress;
  final bool isDone;

  /// For the highlight, where it sits on a picture.
  final bool isLarge;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: isLarge ? 46 : 32,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.all(isLarge ? 1.5 : 1.25),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: AppMotion.of(context, AppMotion.progress),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: isLarge ? 3 : 2.5,
                strokeCap: StrokeCap.round,
                backgroundColor: isLarge
                    ? AppTheme.textPrimary.withValues(alpha: 0.18)
                    : AppTheme.borderSubtle,
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            isDone ? AppIcons.check : AppIcons.add,
            key: ValueKey(isDone),
            size: isLarge ? 22 : 16,
            color: isDone
                ? Theme.of(context).colorScheme.primary
                : AppTheme.textPrimary,
          ),
        ),
      ],
    ),
  );
}
