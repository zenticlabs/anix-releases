import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/views/widgets/stats/stats_formatters.dart';
import 'package:flutter/material.dart';

/// Independent items as bubbles: the size is how many titles, and the closer
/// to the theme's secondary color, the higher the mean score among them.
class StatsBubbleChart extends StatelessWidget {
  const StatsBubbleChart({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.height,
  });

  /// Sorted by count, [minItems] to [maxItems] of them.
  final List<({String label, int count, double meanScore})> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double height;

  static const int minItems = 3;
  static const int maxItems = 8;

  /// The color scale, from the lowest mean score to the highest.
  static List<Color> scale(ColorScheme scheme) => [
    AppTheme.borderSubtle,
    scheme.secondary,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final means = [
      for (final item in items)
        if (item.meanScore > 0) item.meanScore,
    ];
    final low = means.isEmpty ? 0.0 : means.reduce(math.min);
    final high = means.isEmpty ? 0.0 : means.reduce(math.max);
    final [from, to] = scale(scheme);

    Color colorOf(double mean) {
      if (mean <= 0 || high <= low) return from;
      return Color.lerp(from, to, (mean - low) / (high - low))!;
    }

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final circles = packBubbles([
            for (final item in items) item.count,
          ], Size(constraints.maxWidth, height));
          return Stack(
            children: [
              for (var i = 0; i < items.length; i++)
                Positioned.fromRect(
                  rect: circles[i],
                  child: _Bubble(
                    label: items[i].label,
                    count: formatStatsInt(context.l10n, items[i].count),
                    color: colorOf(items[i].meanScore),
                    selected: i == selectedIndex,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Places one circle per count (largest first, area proportional to it, the
/// smallest ones enlarged to stay readable) touching each other, as large as
/// [size] allows and centered in it.
List<Rect> packBubbles(List<int> counts, Size size) {
  if (counts.isEmpty) return const [];
  final largest = math.sqrt(counts.reduce(math.max));
  final radii = [
    for (final count in counts)
      math.max(math.sqrt(count) / math.max(1, largest), 0.5),
  ];
  const gap = 0.06;

  Rect boundsOf(List<Offset> centers) {
    var bounds = Rect.fromCircle(center: centers.first, radius: radii.first);
    for (var i = 1; i < centers.length; i++) {
      bounds = bounds.expandToInclude(
        Rect.fromCircle(center: centers[i], radius: radii[i]),
      );
    }
    return bounds;
  }

  double fill(Rect bounds) =>
      math.max(bounds.width / size.width, bounds.height / size.height);

  final centers = <Offset>[Offset.zero];
  for (var k = 1; k < radii.length; k++) {
    final candidates = <Offset>[
      if (k == 1) Offset(radii[0] + radii[1] + gap, 0),
    ];
    // Every spot touching two of the circles already placed.
    for (var i = 0; i < k; i++) {
      for (var j = i + 1; j < k; j++) {
        final a = radii[i] + radii[k] + gap;
        final b = radii[j] + radii[k] + gap;
        final between = centers[j] - centers[i];
        final d = between.distance;
        if (d > a + b) continue;
        final along = (a * a - b * b + d * d) / (2 * d);
        final across = math.sqrt(math.max(0, a * a - along * along));
        final unit = between / d;
        final base = centers[i] + unit * along;
        final normal = Offset(-unit.dy, unit.dx) * across;
        candidates.addAll([base + normal, base - normal]);
      }
    }
    Offset? best;
    var bestFill = double.infinity;
    for (final candidate in candidates) {
      var free = true;
      for (var i = 0; i < k && free; i++) {
        free =
            (candidate - centers[i]).distance >=
            radii[i] + radii[k] + gap - 0.001;
      }
      if (!free) continue;
      final candidateFill = fill(boundsOf([...centers, candidate]));
      if (candidateFill < bestFill) {
        best = candidate;
        bestFill = candidateFill;
      }
    }
    centers.add(best!);
  }

  final bounds = boundsOf(centers);
  // Two or three bubbles alone shouldn't fill the whole block.
  final scale = math.min(1 / fill(bounds), size.shortestSide * 0.27);
  return [
    for (var i = 0; i < centers.length; i++)
      Rect.fromCircle(
        center: size.center((centers[i] - bounds.center) * scale),
        radius: radii[i] * scale,
      ),
  ];
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.label,
    required this.count,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String count;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = color.computeLuminance() > 0.3
        ? AppTheme.amoledBlack
        : AppTheme.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: color,
        shape: CircleBorder(
          side: selected
              ? const BorderSide(color: AppTheme.textPrimary, width: 2.5)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: FractionallySizedBox(
            widthFactor: 0.8,
            heightFactor: 0.66,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 96),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ),
                    Text(
                      count,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: foreground,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
