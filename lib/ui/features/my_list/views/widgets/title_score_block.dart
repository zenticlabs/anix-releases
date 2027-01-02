import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/score_steps.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_number_input_dialog.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_score_strip.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:flutter/material.dart';

/// The viewer's score, what else has it, and the strip that changes it.
class TitleScoreBlock extends StatelessWidget {
  const TitleScoreBlock({
    super.key,
    required this.entry,
    required this.peers,
    required this.onChanged,
  });

  final MediaListEntry entry;
  final ScorePeers peers;
  final ValueChanged<double> onChanged;

  String get _format => peers.steps.format;

  bool get _isTyped => _format != 'POINT_3' && _format != 'POINT_5';

  Future<void> _type(BuildContext context) async {
    final typed = await showDialog<num>(
      context: context,
      builder: (_) => EntryNumberInputDialog(
        title: context.l10n.score,
        initialValue: entry.score,
        max: peers.steps.max,
        decimal: _format == 'POINT_10_DECIMAL',
      ),
    );
    if (typed != null) onChanged(typed.toDouble());
  }

  String _meaning(BuildContext context) {
    final l10n = context.l10n;
    if (entry.score == 0) return l10n.sheetDragToScore;
    if (peers.isEmpty) return l10n.sheetFirstScore;
    final same = peers.withScore(entry.score);
    if (same.isEmpty) return l10n.sheetFirstWithScore;
    final others = same.length - 1;
    return [
      l10n.sheetSameScoreAs(shortTitle(same.first.media)),
      if (others > 0) '+$others',
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) => TitleSheetBlock(
    padding: const EdgeInsets.only(left: 16),
    value: entry.score == 0
        ? Text(
            context.l10n.noScore,
            style: titleSheetNumber.copyWith(fontSize: 20),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              TitleScoreValue(entry.score, style: titleSheetNumber),
              if (_format != 'POINT_3')
                const Icon(AppIcons.star, size: 17, color: HorizonColors.star),
            ],
          ),
    meaning: _meaning(context),
    onTapValue: _isTyped ? () => _type(context) : null,
    control: TitleScoreStrip(entry: entry, peers: peers, onChanged: onChanged),
  );
}
