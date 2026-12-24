import 'package:flutter/material.dart';

/// One of the tabs side by side under a title's header: its own list, which
/// starts below what stays pinned.
class MediaDetailTabPage extends StatelessWidget {
  const MediaDetailTabPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    primary: true,
    physics: const AlwaysScrollableScrollPhysics(),
    slivers: [
      SliverOverlapInjector(
        handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
      ),
      // A lazy list: sections below the fold are only built and laid out
      // when scrolled near.
      SliverPadding(
        padding: EdgeInsets.only(
          top: 6,
          bottom: 28 + MediaQuery.paddingOf(context).bottom,
        ),
        sliver: SliverList.list(children: children),
      ),
    ],
  );
}
