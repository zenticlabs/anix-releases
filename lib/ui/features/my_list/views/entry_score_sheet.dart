import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_score_editor.dart';
import 'package:flutter/material.dart';

/// Only the score of a title, in the viewer's scoring system: the new one, 0
/// to take it out, or null when dismissed.
Future<double?> showEntryScoreSheet(
  BuildContext context, {
  required String title,
  required String scoreFormat,
  required double score,
}) => showModalBottomSheet<double>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      EntryScoreSheet(title: title, scoreFormat: scoreFormat, score: score),
);

class EntryScoreSheet extends StatefulWidget {
  const EntryScoreSheet({
    super.key,
    required this.title,
    required this.scoreFormat,
    required this.score,
  });

  final String title;
  final String scoreFormat;
  final double score;

  @override
  State<EntryScoreSheet> createState() => _EntryScoreSheetState();
}

class _EntryScoreSheetState extends State<EntryScoreSheet> {
  late double _score = widget.score.clamp(0, _max);

  double get _max => EntryScoreEditor.maxScoreFor(widget.scoreFormat);

  bool get _isFaces => widget.scoreFormat == 'POINT_3';
  bool get _isSymbolic => _isFaces || widget.scoreFormat == 'POINT_5';

  /// One mark per point: a face, or stars that fill up to the score.
  Widget _symbols(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var i = 1; i <= _max.round(); i++)
        Semantics(
          selected: _score.round() == i,
          child: IconButton(
            onPressed: () => setState(() => _score = i.toDouble()),
            tooltip: '$i / ${_max.round()}',
            iconSize: _isFaces ? 44 : 36,
            color: (_isFaces ? _score.round() == i : _score.round() >= i)
                ? AppTheme.scoreAmber
                : AppTheme.textMuted,
            icon: Icon(switch (i) {
              _ when !_isFaces =>
                _score.round() >= i ? AppIcons.star : AppIcons.starOutline,
              1 => AppIcons.sad,
              2 => AppIcons.neutral,
              _ => AppIcons.happy,
            }),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 14),
            Text(
              widget.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.sectionTitleStyle,
            ),
            const SizedBox(height: 14),
            if (_isSymbolic)
              _symbols(context)
            else ...[
              EntryScoreEditor(
                label: l10n.sortYourScore,
                scoreFormat: widget.scoreFormat,
                score: _score,
                onChanged: (score) => setState(() => _score = score),
              ),
              Slider(
                value: _score,
                max: _max,
                divisions: widget.scoreFormat == 'POINT_10' ? 10 : 20,
                semanticFormatterCallback: (score) =>
                    '$score / ${_max.round()}',
                onChanged: (score) => setState(() => _score = score),
              ),
            ],
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_score),
              child: Text(l10n.save),
            ),
            if (widget.score > 0)
              TextButton(
                onPressed: () => Navigator.of(context).pop(0.0),
                child: Text(l10n.entryRemoveScore),
              ),
          ],
        ),
      ),
    );
  }
}
