import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The steps of a suggestion or problem side by side, the ones behind it
/// filled. [onSky] is for AniX's blue card.
class AniXSteps extends StatelessWidget {
  const AniXSteps({super.key, required this.thread, this.onSky = false});

  final AniXThread thread;
  final bool onSky;

  static const double _dot = 13;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = thread.type.steps;
    final current = steps.indexOf(thread.progress);
    final reached = onSky
        ? AppTheme.brandInk
        : Theme.of(context).colorScheme.primary;
    final ahead = onSky
        ? AppTheme.brandInk.withValues(alpha: 0.42)
        : AppTheme.textMuted;
    return Semantics(
      label: thread.progress.label(l10n, thread.type),
      child: ExcludeSemantics(
        // Four names side by side have no room to grow more.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.25,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, step) in steps.indexed)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: _dot + 8,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _StepPainter(
                            isFirst: index == 0,
                            isLast: index == steps.length - 1,
                            isReached: index <= current,
                            isNow: index == current,
                            leadsOn: index < current,
                            reached: reached,
                            ahead: ahead,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          step.label(l10n, thread.type),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11,
                            height: 1.25,
                            fontWeight: index == current
                                ? FontWeight.w800
                                : FontWeight.w700,
                            color: index > current
                                ? (onSky
                                      ? AppTheme.brandInk.withValues(alpha: 0.7)
                                      : AppTheme.textMuted)
                                : (onSky
                                      ? AppTheme.brandInk
                                      : AppTheme.textPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One step's dot, with its halves of the lines to the ones beside it.
class _StepPainter extends CustomPainter {
  const _StepPainter({
    required this.isFirst,
    required this.isLast,
    required this.isReached,
    required this.isNow,
    required this.leadsOn,
    required this.reached,
    required this.ahead,
  });

  final bool isFirst;
  final bool isLast;
  final bool isReached;
  final bool isNow;

  /// Whether the next one was reached too.
  final bool leadsOn;
  final Color reached;
  final Color ahead;

  @override
  void paint(Canvas canvas, Size size) {
    const radius = AniXSteps._dot / 2;
    final center = size.center(Offset.zero);
    final color = isReached ? reached : ahead;
    Paint line(Color color) => Paint()
      ..color = color
      ..strokeWidth = 2;
    if (!isFirst) {
      canvas.drawLine(
        Offset(0, center.dy),
        Offset(center.dx - radius, center.dy),
        line(color),
      );
    }
    if (!isLast) {
      canvas.drawLine(
        Offset(center.dx + radius, center.dy),
        Offset(size.width, center.dy),
        line(leadsOn ? reached : ahead),
      );
    }
    if (isNow) {
      canvas.drawCircle(
        center,
        radius + 4,
        Paint()..color = reached.withValues(alpha: 0.2),
      );
    }
    canvas.drawCircle(
      center,
      isReached ? radius : radius - 1,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = isReached ? PaintingStyle.fill : PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.isReached != isReached ||
      old.isNow != isNow ||
      old.leadsOn != leadsOn ||
      old.reached != reached ||
      old.ahead != ahead;
}
