import 'dart:async';

import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Suri that answers taps: each tap swaps her to the next cheerful pose with
/// a small bounce. A hidden toy, so it stays out of the semantics tree.
class PlayfulSuri extends StatefulWidget {
  const PlayfulSuri({super.key, required this.initialAsset, this.size = 136});

  /// Art shown before the first tap (any Suri image asset).
  final String initialAsset;
  final double size;

  /// Visited in order on tap: only happy poses, never error art.
  static const cheerfulPoses = [
    SuriPose.invite,
    SuriPose.cheering,
    SuriPose.topScore,
    SuriPose.notebook,
    SuriPose.stats,
    SuriPose.saved,
    SuriPose.duoShared,
    SuriPose.postSent,
    SuriPose.appearance,
    SuriPose.importFinished,
    SuriPose.socialHeart,
    SuriPose.checklist,
  ];

  @override
  State<PlayfulSuri> createState() => _PlayfulSuriState();
}

class _PlayfulSuriState extends State<PlayfulSuri>
    with SingleTickerProviderStateMixin {
  int _taps = 0;
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  String get _asset => _taps == 0
      ? widget.initialAsset
      : PlayfulSuri
            .cheerfulPoses[(_taps - 1) % PlayfulSuri.cheerfulPoses.length]
            .assetPath;

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _onTap() {
    unawaited(HapticFeedback.selectionClick());
    setState(() => _taps++);
    unawaited(_bounce.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return ExcludeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: AnimatedBuilder(
          animation: _bounce,
          builder: (context, child) {
            // Squash to 92% and spring back.
            final t = Curves.easeOut.transform(_bounce.value);
            final scale = 1 - 0.08 * (1 - (2 * t - 1).abs());
            return Transform.scale(scale: scale, child: child);
          },
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Image.asset(
              _asset,
              key: ValueKey(_asset),
              width: size,
              height: size,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
            ),
          ),
        ),
      ),
    );
  }
}
