import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/face_fan.dart';
import 'package:anix/ui/core/tabs/pill_row.dart';
import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/tabs/tab_picture.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_header_actions.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sections.dart';
import 'package:flutter/material.dart';

/// My List once it has titles.
class MyListPage extends StatelessWidget {
  const MyListPage({
    super.key,
    required this.viewModel,
    required this.entries,
    required this.avatarUrl,
    required this.tools,
    required this.banners,
    required this.bodyFor,
    required this.emptyState,
  });

  final MyListViewModel viewModel;
  final List<MediaListEntry> entries;
  final String? avatarUrl;

  /// The search and the media type.
  final Widget tools;

  /// Active filters and errors, below the [tools].
  final List<Widget> banners;

  /// The cards, as a sliver.
  final Widget Function(List<MyListSection> sections) bodyFor;
  final Widget emptyState;

  static const _statuses = [
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.paused,
    MediaListStatus.dropped,
    MediaListStatus.repeating,
    null,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = viewModel;
    final picture = vm.coverStory;
    // Rewatching only when it has titles; the user's own lists at the end.
    final statuses = [
      for (final status in _statuses)
        if (status != MediaListStatus.repeating ||
            status == vm.selectedStatus ||
            vm.countForStatus(status) > 0)
          status,
    ];
    final ownLists = vm.customListCounts.keys.toList();
    String count(MediaListStatus status) {
      final titles = vm.allEntries.where((entry) => entry.status == status);
      final label = status.labelFor(l10n, vm.selectedType).toLowerCase();
      return '${titles.length} $label';
    }

    return TabPage(
      actions: MyListHeaderActions(viewModel: vm),
      hero: TabHero(
        picture: picture == null ? null : TabPicture(media: picture),
        leading: FaceFan(
          urls: [avatarUrl],
          size: const Size.square(84),
          step: 0,
        ),
        title: l10n.myList,
        line: TabHeroLine(
          [
            count(MediaListStatus.current),
            count(MediaListStatus.completed),
          ].join(' • '),
        ),
      ),
      resetKey: (vm.selectedType, vm.selectedStatus, vm.customList),
      onRefresh: () => vm.loadLists(forceRefresh: true),
      belowHero: PillRow(
        labels: [
          for (final status in statuses)
            status?.labelFor(l10n, vm.selectedType) ?? l10n.all,
          ...ownLists,
        ],
        selected: switch (vm.customList) {
          null => statuses.indexOf(vm.selectedStatus),
          final name => statuses.length + ownLists.indexOf(name),
        },
        onSelect: (index) => index < statuses.length
            ? vm.setSelectedStatus(statuses[index])
            : vm.selectCustomList(ownLists[index - statuses.length]),
      ),
      tools: tools,
      slivers: [
        for (final banner in banners) SliverToBoxAdapter(child: banner),
        if (entries.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 84),
              child: emptyState,
            ),
          )
        else
          bodyFor(myListSections(l10n, vm, entries)),
      ],
    );
  }
}
