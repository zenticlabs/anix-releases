import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_duel.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_duel_result.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// "Which did you like more?": a few answers place a title among the viewer's
/// others. It only suggests a score, which counts once taken ([onUse]).
class TitleDuel extends StatefulWidget {
  const TitleDuel({
    super.key,
    required this.media,
    required this.newDuel,
    required this.onUse,
  });

  final Media media;
  final ScoreDuel Function() newDuel;
  final ValueChanged<double> onUse;

  /// As tall in the game as in its result.
  static const double minHeight = 372;

  @override
  State<TitleDuel> createState() => _TitleDuelState();
}

class _TitleDuelState extends State<TitleDuel>
    with SingleTickerProviderStateMixin {
  late ScoreDuel _duel = widget.newDuel();
  DuelAnswer? _answer;

  /// 0 to 1 while the last answer plays.
  late final _play = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  @override
  void dispose() {
    _play.dispose();
    super.dispose();
  }

  Future<void> _pick(DuelAnswer answer) async {
    if (_answer != null) return;
    unawaited(HapticFeedback.selectionClick());
    if (!MediaQuery.disableAnimationsOf(context)) {
      setState(() => _answer = answer);
      await _play.forward(from: 0);
      if (!mounted) return;
    }
    setState(() {
      _duel.answer(answer);
      _answer = null;
      _play.value = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rival = _duel.rival;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TitleDuel.minHeight),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: rival == null
              ? [
                  TitleDuelResult(
                    media: widget.media,
                    result: _duel.result!,
                    onUse: widget.onUse,
                    onAgain: () => setState(() => _duel = widget.newDuel()),
                  ),
                ]
              : _game(context, rival),
        ),
      ),
    );
  }

  List<Widget> _game(BuildContext context, MediaListEntry rival) => [
    Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(child: _side(widget.media, DuelAnswer.better)),
        Expanded(
          child: TweenAnimationBuilder<double>(
            key: ValueKey(rival.mediaId),
            tween: Tween(begin: 1, end: 0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 340),
            curve: MyListStepButton.curve,
            builder: (context, t, child) => Opacity(
              opacity: 1 - t,
              child: Transform.translate(
                offset: Offset(60 * t, 0),
                child: Transform.rotate(angle: 0.1 * t, child: child),
              ),
            ),
            child: _side(rival.media, DuelAnswer.worse),
          ),
        ),
      ],
    ),
    const SizedBox(height: 4),
    TextButton(
      onPressed: () => _pick(DuelAnswer.same),
      style: TextButton.styleFrom(
        foregroundColor: HorizonColors.accent,
        minimumSize: const Size(0, 48),
      ),
      child: Text(context.l10n.duelSame),
    ),
  ];

  /// [answer] is what a tap on it says of the title being scored.
  Widget _side(Media media, DuelAnswer answer) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pick(answer),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _play,
            builder: (context, child) => _played(answer, child!),
            child: AspectRatio(
              aspectRatio: 164 / 231,
              child: MediaCover(
                imageUrl: media.bestCover,
                coverColorHex: media.coverColorHex,
                decodeWidth: MyListRow.decodeWidth(context) * 2,
                hero: false,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            media.title.userPreferred,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.3,
              fontWeight: FontWeight.w700,
              color: HorizonColors.text,
            ),
          ),
        ],
      ),
    ),
  );

  /// The one picked hops; a rival that lost falls.
  Widget _played(DuelAnswer side, Widget cover) {
    final answer = _answer;
    if (answer == null) return cover;
    final t = _play.value;
    if (answer == side || answer == DuelAnswer.same) {
      final up = math.sin(math.pi * Curves.easeOut.transform(t));
      return Transform.translate(
        offset: Offset(0, -14 * up),
        child: Transform.rotate(
          angle: -0.05 * up,
          child: Transform.scale(scale: 1 + 0.04 * up, child: cover),
        ),
      );
    }
    if (side == DuelAnswer.better) return cover;
    final down = Curves.easeIn.transform(t);
    return Opacity(
      opacity: 1 - down,
      child: Transform.translate(
        offset: Offset(0, 46 * down),
        child: Transform.rotate(angle: 0.16 * down, child: cover),
      ),
    );
  }
}
