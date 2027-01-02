import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_duel.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:flutter/material.dart';

/// Where a [TitleDuel] left the title: between its neighbors, with the score
/// that puts it there.
class TitleDuelResult extends StatelessWidget {
  const TitleDuelResult({
    super.key,
    required this.media,
    required this.result,
    required this.onUse,
    required this.onAgain,
  });

  final Media media;
  final DuelResult result;
  final ValueChanged<double> onUse;
  final VoidCallback onAgain;

  static const _mark = '\u0001';

  /// The titles' names stand out from the words around them.
  TextSpan _words(AppLocalizations l10n) {
    String name(MediaListEntry entry) =>
        '$_mark${shortTitle(entry.media)}$_mark';
    final (:below, :above, score: _) = result;
    final text = switch ((below, above)) {
      (final below?, final above?) when below.mediaId == above.mediaId =>
        l10n.duelLevel(name(below)),
      (final below?, final above?) => l10n.duelBetween(
        name(below),
        name(above),
      ),
      (final below?, null) => l10n.duelBest(name(below)),
      (_, final above) => l10n.duelLowest(name(above!)),
    };
    return TextSpan(
      children: [
        for (final (i, part) in text.split(_mark).indexed)
          TextSpan(
            text: part,
            style: i.isOdd
                ? const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: HorizonColors.text,
                  )
                : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final score = formatOwnScore(result.score);
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: AppMotion.of(context, const Duration(milliseconds: 520)),
          builder: (context, t, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _neighbor(context, result.below, t, -1)),
              _own(context, t),
              Expanded(child: _neighbor(context, result.above, t, 1)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          _words(l10n),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.35,
            color: HorizonColors.textSoft,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => onUse(result.score),
            style: FilledButton.styleFrom(
              backgroundColor: HorizonColors.accent,
              foregroundColor: HorizonColors.page,
              minimumSize: const Size.fromHeight(54),
              shape: const StadiumBorder(),
            ),
            child: Text(
              l10n.duelUse(score),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        TextButton(
          onPressed: onAgain,
          style: TextButton.styleFrom(
            foregroundColor: HorizonColors.accent,
            minimumSize: const Size(0, 48),
          ),
          child: Text(l10n.duelAgain),
        ),
      ],
    );
  }

  /// Drops into its place.
  Widget _own(BuildContext context, double t) {
    final down = Curves.easeOutBack.transform(t);
    return Opacity(
      opacity: Curves.easeOut.transform(t),
      child: Transform.translate(
        offset: Offset(0, -34 * (1 - down)),
        child: Column(
          children: [
            _cover(context, media, const Size(112, 158), 13),
            const SizedBox(height: 6),
            TitleScoreValue(
              result.score,
              style: titleSheetNumber.copyWith(fontSize: 32, height: 1.15),
            ),
          ],
        ),
      ),
    );
  }

  /// Comes in from its [side] once the title is there.
  Widget _neighbor(
    BuildContext context,
    MediaListEntry? entry,
    double t,
    int side,
  ) {
    if (entry == null) return const SizedBox();
    final come = const Interval(0.35, 1, curve: Curves.easeOut).transform(t);
    return Opacity(
      opacity: come * 0.75,
      child: Transform.translate(
        offset: Offset(30.0 * side * (1 - come), 0),
        child: Padding(
          padding: const EdgeInsets.only(top: 33),
          child: Column(
            children: [
              _cover(context, entry.media, const Size(76, 107), 10),
              const SizedBox(height: 4),
              TitleScoreValue(
                entry.score,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  color: HorizonColors.textSoft,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cover(BuildContext context, Media media, Size size, double radius) =>
      SizedBox.fromSize(
        size: size,
        child: MediaCover(
          imageUrl: media.bestCover,
          coverColorHex: media.coverColorHex,
          decodeWidth: MyListRow.decodeWidth(context) * 2,
          borderRadius: radius,
          hero: false,
        ),
      );
}
