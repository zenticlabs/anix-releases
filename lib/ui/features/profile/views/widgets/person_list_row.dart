import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_step_button.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_undo_pill.dart';
import 'package:anix/ui/features/profile/view_models/person_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A title of another person's list, as the viewer's own are: under it, where
/// the viewer has it, or a button that plans it.
class PersonListRow extends StatefulWidget {
  const PersonListRow({
    super.key,
    required this.entry,
    required this.scoreFormat,
    required this.place,
    required this.onTap,
    this.onAdd,
    this.onUndo,
  });

  final MediaListEntry entry;

  /// The system its owner scores in.
  final String scoreFormat;

  /// Where it is on the viewer's list.
  final OwnPlace? place;
  final VoidCallback onTap;
  final VoidCallback? onAdd;
  final VoidCallback? onUndo;

  @override
  State<PersonListRow> createState() => _PersonListRowState();
}

class _PersonListRowState extends State<PersonListRow> {
  final _undoKey = GlobalKey();
  bool _isPressed = false;

  void _press({required bool isDown}) {
    if (_isPressed != isDown) setState(() => _isPressed = isDown);
  }

  void _tap(TapUpDetails details) {
    _press(isDown: false);
    if (widget.onUndo case final onUndo?
        when MyListUndoPill.isHit(_undoKey, details.globalPosition)) {
      unawaited(HapticFeedback.selectionClick());
      return onUndo();
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 20, bottom: 22),
    child: AnimatedScale(
      scale: _isPressed ? MyListPress.scale : 1,
      duration: AppMotion.of(context, const Duration(milliseconds: 140)),
      curve: MyListStepButton.curve,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(isDown: true),
        onTapCancel: () => _press(isDown: false),
        onTapUp: _tap,
        child: Row(
          children: [
            MediaCover(
              imageUrl: widget.entry.media.bestCover,
              coverColorHex: widget.entry.media.coverColorHex,
              width: MyListRow.cover.width,
              height: MyListRow.cover.height,
              decodeWidth: MyListRow.decodeWidth(context),
              borderRadius: MyListRow.coverRadius,
            ),
            const SizedBox(width: 16),
            Expanded(child: _texts(context)),
            if (widget.onAdd case final onAdd?)
              _addButton(context, onAdd)
            else
              const SizedBox(width: 20),
          ],
        ),
      ),
    ),
  );

  Widget _texts(BuildContext context) {
    final entry = widget.entry;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          // The name breaks where it does beside a button.
          padding: EdgeInsets.only(right: widget.onAdd == null ? 36 : 0),
          child: Text(
            entry.media.title.userPreferred,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: MyListRow.nameStyle,
          ),
        ),
        const SizedBox(height: 4.6),
        MyListRowLine(
          entry: entry.copyWith(
            score: ScoreScale.own(entry.score, widget.scoreFormat),
          ),
        ),
        if (widget.place case final place?) ...[
          const SizedBox(height: 3),
          _own(context, place),
        ],
      ],
    );
  }

  static const _mark = '\u0000';

  Widget _own(BuildContext context, OwnPlace place) {
    final l10n = context.l10n;
    final [before, after] = l10n.onYourListAs(_mark).split(_mark);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: before),
                TextSpan(
                  text: [
                    place.status.labelFor(l10n, widget.entry.media.type),
                    if (place.score > 0) formatOwnScore(place.score),
                  ].join('  •  '),
                  style: const TextStyle(color: HorizonColors.textSoft),
                ),
                TextSpan(text: after),
              ],
            ),
            style: MyListRowLine.style.copyWith(color: HorizonColors.textDim),
          ),
          if (widget.onUndo case final onUndo?)
            MyListUndoPill(onUndo, boxKey: _undoKey),
        ],
      ),
    );
  }

  Widget _addButton(BuildContext context, VoidCallback onAdd) {
    final label = context.l10n.addToPlanningHint(
      widget.entry.media.title.userPreferred,
    );
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          unawaited(HapticFeedback.lightImpact());
          onAdd();
        },
        child: const Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 20, 8),
          child: SizedBox.square(
            dimension: 40,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: HorizonColors.control,
                shape: CircleBorder(),
              ),
              child: Center(
                child: MyListIcon(
                  MyListGlyph.save,
                  size: 21,
                  color: HorizonColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
