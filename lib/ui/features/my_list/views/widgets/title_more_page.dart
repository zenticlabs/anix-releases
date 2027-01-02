import 'dart:async';

import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/features/my_list/view_models/title_sheet_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_date_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_count_block.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// What of a title is changed less often: its dates, how many times it was
/// seen again, notes, who sees it, and taking it off the lists.
class TitleMorePage extends StatefulWidget {
  const TitleMorePage({
    super.key,
    required this.viewModel,
    required this.onRemove,
  });

  final TitleSheetViewModel viewModel;
  final VoidCallback onRemove;

  @override
  State<TitleMorePage> createState() => _TitleMorePageState();
}

class _TitleMorePageState extends State<TitleMorePage> {
  late final _notes = TextEditingController(
    text: widget.viewModel.entry.notes ?? '',
  );
  bool _isRemoving = false;

  TitleSheetViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onChange);
  }

  /// Only an undo changes them from outside.
  void _onChange() {
    final notes = _vm.entry.notes ?? '';
    if (notes != _notes.text.trim() && !_vm.canUndo) _notes.text = notes;
  }

  @override
  void dispose() {
    _vm.removeListener(_onChange);
    _notes.dispose();
    super.dispose();
  }

  void _remove() {
    unawaited(HapticFeedback.mediumImpact());
    if (_isRemoving) return widget.onRemove();
    setState(() => _isRemoving = true);
  }

  /// A whole date in figures, which fits beside another.
  String _text(FuzzyDate date) {
    if (date.isEmpty) return '—';
    if (date.day == null) return EntryDateField.format(context, date);
    return DateFormat.yMd(
      Localizations.localeOf(context).toString(),
    ).format(date.toDateTime()!);
  }

  Widget _date(String label, FuzzyDate date, ValueChanged<FuzzyDate> onPick) =>
      MyListFilterField(
        label: label,
        value: _text(date),
        color: date.isEmpty ? HorizonColors.textDim : HorizonColors.text,
        onOpen: () async {
          final picked = await EntryDateField.pick(context, date);
          if (picked != null && mounted) onPick(picked);
        },
        onClear: date.isEmpty ? null : () => onPick(FuzzyDate.empty),
        clearLabel: context.l10n.clearDate,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = _vm.entry;
    final repeats = entry.media.type == MediaType.manga
        ? l10n.rereads
        : l10n.rewatches;
    final start = _date(l10n.startDate, entry.startedAt, _vm.setStartedAt);
    final end = _date(l10n.endDate, entry.completedAt, _vm.setCompletedAt);
    final error = Theme.of(context).colorScheme.error;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLargeText(context)) ...[
            start,
            const SizedBox(height: 8),
            end,
          ] else
            Row(
              spacing: 8,
              children: [
                Expanded(child: start),
                Expanded(child: end),
              ],
            ),
          const SizedBox(height: 8),
          TitleCountBlock(
            value: entry.repeat.toDouble(),
            meaning: repeats,
            dialogTitle: repeats,
            max: 99,
            onChanged: (value) => _vm.setRepeat(value.round()),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _notes,
            onChanged: _vm.setNotes,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(
              fontSize: 15,
              letterSpacing: 0,
              color: HorizonColors.text,
            ),
            decoration: InputDecoration(
              hintText: l10n.personalNotesHint,
              hintStyle: const TextStyle(
                fontSize: 15,
                letterSpacing: 0,
                color: HorizonColors.textDim,
              ),
              filled: true,
              fillColor: HorizonColors.control,
              contentPadding: const EdgeInsets.all(16),
              border: _border,
              enabledBorder: _border,
              focusedBorder: _border,
            ),
          ),
          const SizedBox(height: 4),
          AppSwitchTile(
            title: l10n.privateEntry,
            value: entry.isPrivate,
            onChanged: _vm.setPrivate,
            padding: const EdgeInsets.only(left: 4),
            titleStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: HorizonColors.text,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: _remove,
              style: TextButton.styleFrom(
                foregroundColor: error,
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              icon: const Icon(AppIcons.delete, size: 20),
              label: Text(
                _isRemoving ? l10n.sheetTapToRemove : l10n.removeFromList,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static final _border = OutlineInputBorder(
    borderRadius: MyListFilterField.radius,
    borderSide: BorderSide.none,
  );
}
