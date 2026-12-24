import 'package:anix/ui/core/tabs/over_picture.dart';
import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_part.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_tab_header.dart';
import 'package:anix/ui/core/widgets/section_blend.dart';
import 'package:flutter/material.dart';

/// A main tab in which everything scrolls as one page: the [hero]
/// (a `TabHero`) from the very top of the screen with the [actions] on
/// it, the pills [belowHero], the [tools], which stop under the status bar,
/// then the [slivers].
class TabPage extends StatefulWidget {
  const TabPage({
    super.key,
    this.actions,
    required this.hero,
    this.belowHero,
    this.tools,
    required this.slivers,
    required this.onRefresh,
    this.controller,
    this.overlay,
    this.resetKey,
    this.section,
  });

  final Widget? actions;
  final Widget hero;
  final Widget? belowHero;
  final Widget? tools;
  final List<Widget> slivers;
  final Future<void> Function() onRefresh;
  final ScrollController? controller;

  /// Takes the title row's place, pinned.
  final Widget? overlay;

  /// The page goes back to its top when this changes.
  final Object? resetKey;

  /// What the page shows; it dissolves into the new one when this changes.
  final Object? section;

  @override
  State<TabPage> createState() => _TabPageState();
}

class _TabPageState extends State<TabPage> {
  final _offset = ValueNotifier<double>(0);

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  /// Another list starts at its own top.
  @override
  void didUpdateWidget(TabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetKey == widget.resetKey) return;
    final controller =
        widget.controller ?? PrimaryScrollController.maybeOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller != null && controller.hasClients) {
        controller.jumpTo(0);
      }
    });
  }

  bool _follow(ScrollMetrics metrics, int depth) {
    if (depth == 0 && metrics.axis == Axis.vertical) {
      _offset.value = metrics.pixels;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).top;
    final heroHeight = TabHero.heightOf(context);
    final header = TabPart(
      TabPartKind.header,
      child: AppTabHeader(title: '', trailing: widget.actions),
    );
    final tools = widget.tools;
    final belowHero = widget.belowHero;
    final page = MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) => _follow(n.metrics, n.depth),
        child: NotificationListener<ScrollMetricsNotification>(
          onNotification: (n) => _follow(n.metrics, n.depth),
          child: RefreshIndicator(
            edgeOffset: inset,
            onRefresh: widget.onRefresh,
            child: CustomScrollView(
              controller: widget.controller,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                // Keeps the status bar readable once the picture is gone.
                TabPart.sliver(
                  TabPartKind.header,
                  child: PinnedHeaderSliver(
                    child: ValueListenableBuilder<double>(
                      valueListenable: _offset,
                      builder: (context, offset, _) {
                        final gone = heroHeight - inset - 90;
                        return ColoredBox(
                          color: AppTheme.amoledBlack.withValues(
                            alpha: ((offset - gone) / 60).clamp(0, 1),
                          ),
                          child: SizedBox(
                            height: inset,
                            width: double.infinity,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  key: const ValueKey('tab_top'),
                  child: SizedBox(
                    height: heroHeight - inset,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          top: -inset,
                          left: 0,
                          right: 0,
                          height: heroHeight,
                          child: widget.hero,
                        ),
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: OverPicture(child: header),
                        ),
                      ],
                    ),
                  ),
                ),
                if (belowHero != null)
                  TabPart.sliver(
                    TabPartKind.rest,
                    child: SliverToBoxAdapter(child: belowHero),
                  ),
                if (tools != null)
                  TabPart.sliver(
                    TabPartKind.rest,
                    key: const ValueKey('tab_tools'),
                    child: PinnedHeaderSliver(
                      child: ColoredBox(
                        color: AppTheme.amoledBlack,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                          child: tools,
                        ),
                      ),
                    ),
                  ),
                for (final sliver in widget.slivers)
                  TabPart.sliver(TabPartKind.rest, child: sliver),
              ],
            ),
          ),
        ),
      ),
    );
    final overlay = widget.overlay;
    return TabParts(
      child: Scaffold(
        // The shell's page color shows, so that two tabs can blend.
        backgroundColor: Colors.transparent,
        body: Stack(
          fit: StackFit.expand,
          children: [
            SectionBlend(section: widget.section, child: page),
            if (overlay != null)
              Align(
                alignment: Alignment.topCenter,
                child: ColoredBox(
                  color: AppTheme.amoledBlack,
                  child: SafeArea(bottom: false, child: overlay),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
