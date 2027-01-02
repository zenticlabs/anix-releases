import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_look.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:flutter/material.dart';

/// Sends [child] over the page from [from] to the point [to], shrinking to
/// [scale] and turning by [turns] on its way. Each axis has its own pace, and
/// that bends the way into an arc.
void flyOver(
  BuildContext context, {
  required Rect from,
  required Offset to,
  required Duration time,
  required double scale,
  required double turns,
  required Widget child,
}) {
  final overlay = Overlay.of(context);
  final origin = overlay.context.findRenderObject();
  final shift = origin is RenderBox
      ? origin.localToGlobal(Offset.zero)
      : Offset.zero;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _Flight(
      from: from.shift(-shift),
      to: to - shift,
      time: time,
      scale: scale,
      turns: turns,
      onEnd: () => entry.remove(),
      child: child,
    ),
  );
  overlay.insert(entry);
}

class _Flight extends StatefulWidget {
  const _Flight({
    required this.from,
    required this.to,
    required this.time,
    required this.scale,
    required this.turns,
    required this.onEnd,
    required this.child,
  });

  final Rect from;
  final Offset to;
  final Duration time;
  final double scale;
  final double turns;
  final VoidCallback onEnd;
  final Widget child;

  @override
  State<_Flight> createState() => _FlightState();
}

class _FlightState extends State<_Flight> with SingleTickerProviderStateMixin {
  static const _across = Cubic(0.45, 0, 0.7, 1);
  static const _up = Cubic(0.3, 0.1, 0.3, 1);

  late final _way = AnimationController(vsync: this, duration: widget.time);

  @override
  void initState() {
    super.initState();
    unawaited(_way.forward().then((_) => widget.onEnd()));
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final move = widget.to - widget.from.center;
    return Positioned.fromRect(
      rect: widget.from,
      child: IgnorePointer(
        child: ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _way,
            child: widget.child,
            builder: (context, child) {
              final x = _across.transform(_way.value);
              final y = _up.transform(_way.value);
              // It goes in at the very end, once it is almost there.
              final near = y <= 0.9 ? y / 0.9 * 0.94 : 0.94 + (y - 0.9) * 0.6;
              return Opacity(
                opacity: y <= 0.9 ? 1 : ((1 - y) * 10).clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(move.dx * x, move.dy * near),
                  child: Transform.rotate(
                    angle: widget.turns * math.pi * 2 * near,
                    child: Transform.scale(
                      scale: 1 + (widget.scale - 1) * near,
                      child: child,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The cover of [move]'s title, and the X of a finished one, on their way from
/// its row to the other list's tab.
void flyTitle(
  BuildContext context,
  ListMove move, {
  required Rect? cover,
  required Rect? button,
  required Offset to,
}) {
  final isLarge =
      cover != null &&
      cover.height > MyListRow.largeCover.height - 1 &&
      cover.width < MyListRow.largeCover.width + 1;
  if (cover != null) {
    flyOver(
      context,
      from: cover,
      to: to,
      time: ListMoves.coverFlight,
      scale: move.isFinish && isLarge ? 0.32 : 21.5 / cover.width,
      turns: (move.isFinish ? 8 : -8) / 360,
      child: MediaCover(
        imageUrl: move.entry.media.bestCover,
        coverColorHex: move.entry.media.coverColorHex,
        decodeWidth: MyListRow.decodeWidth(context),
        borderRadius: ListViewMode.list.rowCoverRadius,
        hero: false,
      ),
    );
  }
  if (!move.isFinish || button == null) return;
  flyOver(
    context,
    // Smaller, as it is there, but in the detailed rows.
    from: isLarge || cover?.width == ListViewMode.list.rowCover.width
        ? button
        : button.deflate(4),
    to: to,
    time: ListMoves.crossFlight,
    scale: 0.6,
    turns: 0.5,
    child: const FinishCross(),
  );
}
