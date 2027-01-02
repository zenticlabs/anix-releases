import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/cover_foot.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_progress_words.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:flutter/material.dart';

/// The one thing a cover of the grid says of its title: how far the viewer is,
/// what comes, how long it is or its score.
class MyListCellFact extends StatelessWidget {
  const MyListCellFact({super.key, required this.entry, this.move, this.none});

  final MediaListEntry entry;
  final ListMove? move;

  /// Instead of the length of a finished title without a score.
  final String? none;

  static const TextStyle _style = CoverFoot.textStyle;

  Widget _text(String text, [Color? color]) =>
      Text(text, maxLines: 1, style: _style.copyWith(color: color));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final move = this.move;
    if (move != null && !move.isFinish) return _text(l10n.listStarted);
    if (move == null) {
      switch (entry.status) {
        case MediaListStatus.completed:
          return entry.score > 0
              ? _score()
              : _text(none ?? myListCoverLength(l10n, entry.media));
        case MediaListStatus.planning when entry.progress == 0:
          return _text(myListCoverLength(l10n, entry.media));
        default:
          final toWatch = myListToWatch(entry);
          if (toWatch > 0) {
            return _text(l10n.countToWatch(toWatch), HorizonColors.accent);
          }
          if (myListNext(context, entry) case final next?) return _text(next);
      }
    }
    return MyListProgressWords(
      entry: entry,
      progress: myListCoverProgress(l10n, entry),
      isFinished: move != null,
      done: l10n.listDone,
      style: _style,
    );
  }

  Widget _score() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(AppIcons.star, size: 14, color: HorizonColors.star),
      const SizedBox(width: 4),
      _text(formatOwnScore(entry.score)),
    ],
  );
}
