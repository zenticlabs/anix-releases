import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// What stands over the titles: the [line] about the list or, in its place, a
/// [moment]. One that leaves by itself gives its room back slowly; any other
/// change (a search, a filter) is at once, like the titles under it.
class MyListTopLine extends StatefulWidget {
  const MyListTopLine({
    super.key,
    required this.moment,
    required this.line,
    required this.builder,
  });

  final ListMoment? moment;
  final Widget line;
  final Widget Function(ListMoment moment) builder;

  @override
  State<MyListTopLine> createState() => _MyListTopLineState();
}

class _MyListTopLineState extends State<MyListTopLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _leaving;
  late final CurvedAnimation _eased;
  late final Animation<double> _left;

  /// The moment on its way out.
  ListMoment? _last;

  @override
  void initState() {
    super.initState();
    _leaving = AnimationController(vsync: this, value: 1);
    _eased = CurvedAnimation(parent: _leaving, curve: Curves.easeOutCubic);
    _left = ReverseAnimation(_eased);
  }

  @override
  void didUpdateWidget(MyListTopLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.moment;
    if (old?.id == widget.moment?.id) return;
    final leaves = widget.moment == null && (old?.isOver ?? false);
    _last = leaves ? old : null;
    if (leaves) {
      _leaving
        ..duration = AppMotion.of(context, AppMotion.finish)
        ..forward(from: 0).whenComplete(() {
          if (mounted) setState(() => _last = null);
        });
    }
  }

  @override
  void dispose() {
    _eased.dispose();
    _leaving.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.moment case final moment?) {
      return KeyedSubtree(
        key: ValueKey(moment.id),
        child: widget.builder(moment),
      );
    }
    final last = _last;
    if (last == null) return widget.line;
    // Between them they go from the height of one to that of the other.
    return Column(
      children: [
        IgnorePointer(
          child: ExcludeSemantics(child: _part(_left, widget.builder(last))),
        ),
        _part(_eased, widget.line),
      ],
    );
  }

  Widget _part(Animation<double> part, Widget child) => SizeTransition(
    sizeFactor: part,
    child: FadeTransition(opacity: part, child: child),
  );
}
