import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One tab of [UnderlineTabs].
class UnderlineTab {
  const UnderlineTab(this.label);

  final String label;
}

/// A quiet row of text tabs with an accent underline that slides to the
/// selected one, over a hairline; scrolls sideways when the tabs don't fit.
/// For filters inside a section (list statuses, activity kinds), below the
/// pill tabs.
class UnderlineTabs extends StatefulWidget {
  const UnderlineTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelect,
    this.inset = 0,
  });

  final List<UnderlineTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  /// Before the first tab and after the last, for a row that scrolls up to
  /// the screen's edges.
  final double inset;

  @override
  State<UnderlineTabs> createState() => _UnderlineTabsState();
}

class _UnderlineTabsState extends State<UnderlineTabs>
    with TickerProviderStateMixin {
  TabController? _controller;

  TabController _newController() => TabController(
    length: widget.tabs.length,
    initialIndex: widget.selectedIndex,
    animationDuration: AppMotion.of(context, AppMotion.slide),
    vsync: this,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = AppMotion.of(context, AppMotion.slide);
    if (_controller?.animationDuration == duration) return;
    _controller?.dispose();
    _controller = _newController();
  }

  @override
  void didUpdateWidget(UnderlineTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_controller?.length != widget.tabs.length) {
      _controller?.dispose();
      _controller = _newController();
    } else {
      _follow();
    }
  }

  void _follow() {
    if (_controller?.index != widget.selectedIndex) {
      _controller?.animateTo(widget.selectedIndex);
    }
  }

  void _select(int index) {
    if (index == widget.selectedIndex) return;
    HapticFeedback.selectionClick();
    widget.onSelect(index);
    // The bar already moved: back it goes if the change was refused.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _follow();
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      fontSize: 13.5,
      letterSpacing: 0,
      fontFeatures: AppTheme.tabularFigures,
    );
    return TabBar(
      controller: _controller,
      onTap: _select,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: EdgeInsets.symmetric(horizontal: widget.inset),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10),
      dividerColor: AppTheme.surfaceCard,
      dividerHeight: 1,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
      labelColor: AppTheme.textPrimary,
      unselectedLabelColor: AppTheme.textSecondary,
      labelStyle: style.copyWith(fontWeight: FontWeight.w800),
      unselectedLabelStyle: style.copyWith(fontWeight: FontWeight.w600),
      tabs: [
        for (final tab in widget.tabs)
          Tab(height: 44, child: Text(tab.label, maxLines: 1)),
      ],
    );
  }
}
