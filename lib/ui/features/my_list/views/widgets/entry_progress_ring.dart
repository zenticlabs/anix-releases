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
  });

  final double progress;
  final bool isDone;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 46,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.all(1.5),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: AppMotion.of(context, AppMotion.progress),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 3,
                strokeCap: StrokeCap.round,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.22),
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
            size: 22,
            color: isDone
                ? Theme.of(context).colorScheme.primary
                : AppTheme.textPrimary,
          ),
        ),
      ],
    ),
  );
}
