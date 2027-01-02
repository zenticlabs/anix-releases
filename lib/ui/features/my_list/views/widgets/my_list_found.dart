import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/view_models/list_found_elsewhere.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_heading.dart';
import 'package:flutter/material.dart';

/// What a search found in the viewer's other lists, each under its name, when
/// the open one has nothing.
class MyListFound extends StatelessWidget {
  const MyListFound({
    super.key,
    required this.groups,
    required this.viewModel,
    required this.banners,
    required this.rowBuilder,
  });

  final List<FoundGroup> groups;
  final MyListViewModel viewModel;
  final List<Widget> banners;
  final Widget Function(MediaListEntry entry) rowBuilder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = <WidgetBuilder>[for (final banner in banners) (_) => banner];
    for (final (i, group) in groups.indexed) {
      // One may have been taken off the lists meanwhile.
      final entries = [for (final id in group.ids) ?viewModel.findEntry(id)];
      if (entries.isEmpty) continue;
      final list = group.status.labelFor(l10n, viewModel.selectedType);
      rows
        ..add((_) => MyListHeading(l10n.stateFoundIn(list), isFirst: i == 0))
        ..addAll([for (final entry in entries) (_) => rowBuilder(entry)]);
    }
    return ListView.builder(
      primary: true,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) => rows[index](context),
    );
  }
}
