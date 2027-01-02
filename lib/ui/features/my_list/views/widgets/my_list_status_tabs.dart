import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/options_sheet.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_tabs.dart';
import 'package:flutter/material.dart';

/// The viewer's lists as tabs: one for each of [statuses], and one for all of
/// their own lists.
class MyListStatusTabs extends StatelessWidget {
  const MyListStatusTabs({
    super.key,
    required this.tabsKey,
    required this.viewModel,
    required this.moves,
    required this.statuses,
    required this.isKnown,
  });

  final GlobalKey<MyListTabsState> tabsKey;
  final MyListViewModel viewModel;
  final ListMoves moves;
  final List<MediaListStatus?> statuses;

  /// Without the titles there is nothing to count.
  final bool isKnown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final own = viewModel.customListCounts;
    final open = viewModel.customList;
    return MyListTabs(
      key: tabsKey,
      selected: open == null
          ? statuses.indexOf(viewModel.selectedStatus)
          : statuses.length,
      tabs: [
        for (final status in statuses)
          (
            label: status?.labelFor(l10n, viewModel.selectedType) ?? l10n.all,
            count: isKnown ? moves.countFor(status) : null,
            opensMore: false,
          ),
        if (own.isNotEmpty || open != null)
          (
            label:
                open ??
                (own.length == 1 ? own.keys.single : l10n.listYourLists),
            count: isKnown ? own[open] ?? 0 : null,
            opensMore: own.length > 1,
          ),
      ],
      onSelect: (index) {
        if (index < statuses.length) {
          viewModel.setSelectedStatus(statuses[index]);
        } else if (own.length == 1) {
          viewModel.selectCustomList(own.keys.single);
        } else {
          unawaited(_pickOwnList(context, own));
        }
      },
    );
  }

  Future<void> _pickOwnList(
    BuildContext context,
    Map<String, int> lists,
  ) async {
    final picked = await showOptionsSheet<String>(
      context,
      title: context.l10n.listYourLists,
      selected: viewModel.customList,
      options: [
        for (final MapEntry(key: name, value: count) in lists.entries)
          (
            value: name,
            icon: null,
            label: name,
            hint: context.l10n.titlesCount(count),
          ),
      ],
    );
    if (picked != null) viewModel.selectCustomList(picked);
  }
}
