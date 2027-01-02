import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_pill.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:anix/ui/core/widgets/pick_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_key.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_pick_row.dart';
import 'package:flutter/material.dart';

/// The page of the filters with several picks (genres, tags): a key says
/// whether a tap wants one or leaves it out, and another tap undoes it.
class MyListFilterPicks extends StatefulWidget {
  const MyListFilterPicks({
    super.key,
    required this.options,
    required this.picks,
    required this.searchHint,
    required this.onChanged,
  });

  final List<MultiPickOption> options;
  final MultiPicks picks;
  final String searchHint;
  final ValueChanged<MultiPicks> onChanged;

  @override
  State<MyListFilterPicks> createState() => _MyListFilterPicksState();
}

class _MyListFilterPicksState extends State<MyListFilterPicks> {
  /// Set once: a row never moves under the finger.
  late final _options = MultiPickField.pickedFirst(
    widget.options,
    widget.picks,
  );
  var _query = '';
  var _leavesOut = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final MultiPicks(:included, :excluded) = widget.picks;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final option in _options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Column(
            children: [
              if (_options.length >= PickSheetFrame.searchFrom) ...[
                SearchPill(
                  onSheet: true,
                  color: HorizonColors.control,
                  hintText: widget.searchHint,
                  onChanged: (text) => setState(() => _query = text),
                ),
                const SizedBox(height: 12),
              ],
              MyListKey(
                isWide: true,
                semanticsLabel: l10n.pickModeHint,
                sides: [
                  (
                    label: l10n.pickInclude,
                    color: HorizonColors.accent,
                    icon: null,
                  ),
                  (
                    label: l10n.pickExclude,
                    color: HorizonColors.finish,
                    icon: null,
                  ),
                ],
                picked: _leavesOut ? 1 : 0,
                onPick: (i) => setState(() => _leavesOut = i == 1),
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.noResults,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: HorizonColors.textDim),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  itemCount: shown.length,
                  itemBuilder: (_, i) {
                    final (:value, :label, :count) = shown[i];
                    return MyListPickRow(
                      label: label,
                      count: count,
                      mark: included.contains(value)
                          ? PickMark.picked
                          : excluded.contains(value)
                          ? PickMark.excluded
                          : PickMark.none,
                      onTap: () => widget.onChanged(
                        widget.picks.marked(value, out: _leavesOut),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
