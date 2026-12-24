import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/pill_row.dart';
import 'package:anix/ui/core/tabs/tab_page.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/widgets/media_card.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/widgets/explore_hero.dart';
import 'package:flutter/material.dart';

/// Explore while nothing is searched. Its pills start at "All", with every
/// row; any other shows one list as a grid, whose first titles take turns at
/// the top.
class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    required this.viewModel,
    required this.isSeason,
    required this.actions,
    required this.tools,
    required this.banners,
    required this.rows,
    required this.onOpenDetails,
    required this.onSeeAll,
  });

  final DiscoverViewModel viewModel;

  /// Whether the season's titles are in front, else what is trending.
  final bool isSeason;
  final Widget actions;
  final Widget tools;
  final List<Widget> banners;

  /// The rows of covers under "All".
  final List<Widget> rows;
  final ValueChanged<Media> onOpenDetails;
  final void Function(DiscoverBrowseKind kind, List<Media> shown) onSeeAll;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

typedef _Group = ({DiscoverBrowseKind kind, String title, List<Media> items});

class _ExplorePageState extends State<ExplorePage> {
  /// Null is "All".
  DiscoverBrowseKind? _kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    final season = l10n.seasonName(
      vm.currentSeason.label(l10n),
      vm.currentYear,
    );
    final groups = <_Group>[
      if (widget.isSeason)
        (kind: DiscoverBrowseKind.season, title: season, items: vm.seasonal),
      (
        kind: DiscoverBrowseKind.trending,
        title: l10n.trendingNow,
        items: vm.trending,
      ),
      (
        kind: DiscoverBrowseKind.topRated,
        title: l10n.topRated,
        items: vm.topRated,
      ),
    ].where((group) => group.items.isNotEmpty).toList();
    final selected = groups.indexWhere((group) => group.kind == _kind);
    // "All" has the season in front, or what is trending.
    final front = groups[selected < 0 ? 0 : selected];
    return TabPage(
      actions: widget.actions,
      hero: ExploreHero(
        key: ValueKey((vm.filter.type, front.kind)),
        title: front.title,
        items: front.items.take(ExploreHero.count).toList(),
        onTapMedia: widget.onOpenDetails,
      ),
      belowHero: PillRow(
        labels: [l10n.all, for (final group in groups) group.title],
        selected: selected + 1,
        onSelect: (index) =>
            setState(() => _kind = index == 0 ? null : groups[index - 1].kind),
      ),
      resetKey: vm.filter.type,
      onRefresh: () => vm.loadShowcase(force: true),
      tools: widget.tools,
      slivers: [
        for (final banner in widget.banners) SliverToBoxAdapter(child: banner),
        if (selected < 0) ...[
          SliverList.list(
            key: const ValueKey('explore_rows'),
            children: widget.rows,
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 28)),
        ] else
          ..._grid(context, front),
      ],
    );
  }

  List<Widget> _grid(BuildContext context, _Group group) {
    final l10n = context.l10n;
    final width = (MediaQuery.sizeOf(context).width - 32 - 20) / 3;
    // A cover, two lines of title and one of facts.
    final text = MediaQuery.textScalerOf(context).scale(58);
    final items = group.items;
    return [
      SliverPadding(
        key: ValueKey(group.kind),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        sliver: SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 10,
            mainAxisSpacing: 14,
            mainAxisExtent: width / 0.7 + 10 + text,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) => TweenAnimationBuilder<double>(
            key: ValueKey('explore_${items[index].id}'),
            tween: Tween(begin: 0, end: 1),
            duration: AppMotion.of(context, AppMotion.content),
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: MediaPosterCard(
              media: items[index],
              width: width,
              subtitle: items[index].posterLine(l10n),
              onTap: () => widget.onOpenDetails(items[index]),
            ),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Center(
            child: TextButton(
              onPressed: () => widget.onSeeAll(group.kind, items),
              child: Text(l10n.seeAll),
            ),
          ),
        ),
      ),
    ];
  }
}
