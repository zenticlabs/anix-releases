import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';

/// Entries shown together, under their [title] when the list is split;
/// [byAiringDay] lists them as an agenda of their next episodes.
typedef MyListSection = ({
  String? title,
  List<MediaListEntry> entries,
  bool byAiringDay,
});

/// The cards under the highlight: what can be watched or started now, which
/// the highlight already introduces, then what is still to come, under its
/// own title.
List<MyListSection> myListSections(
  AppLocalizations l10n,
  MyListViewModel vm,
  List<MediaListEntry> entries,
) {
  final highlighted = vm.highlight?.id;
  final others = [
    for (final entry in entries)
      if (entry.id != highlighted) entry,
  ];
  if (!vm.isSplit) {
    return [(title: null, entries: others, byAiringDay: false)];
  }
  final isPlanning = vm.selectedStatus == MediaListStatus.planning;
  return [
    (
      title: null,
      entries: others.where((e) => !vm.isToCome(e)).toList(),
      byAiringDay: false,
    ),
    (
      title: isPlanning ? l10n.sectionUnreleased : l10n.sectionCaughtUp,
      entries: others.where(vm.isToCome).toList(),
      byAiringDay: !isPlanning,
    ),
  ].where((section) => section.entries.isNotEmpty).toList();
}
