import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row_line.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_texts.dart';
import 'package:anix/ui/features/my_list/views/widgets/rolling_number.dart';
import 'package:flutter/material.dart';

/// How far the title is. Its last episode rolls in, then the words say that
/// the title is done.
class MyListProgressWords extends StatefulWidget {
  const MyListProgressWords({
    super.key,
    required this.entry,
    required this.progress,
    required this.isFinished,
    this.done,
    this.style = MyListRowLine.style,
  });

  final MediaListEntry entry;
  final CountedLine progress;
  final bool isFinished;

  /// What it says once done; null is the name of the completed titles' list.
  final String? done;
  final TextStyle style;

  @override
  State<MyListProgressWords> createState() => _MyListProgressWordsState();
}

class _MyListProgressWordsState extends State<MyListProgressWords>
    with SingleTickerProviderStateMixin {
  late final _done = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 570),
  );

  @override
  void initState() {
    super.initState();
    if (widget.isFinished) _done.forward();
  }

  @override
  void didUpdateWidget(MyListProgressWords oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFinished == widget.isFinished) return;
    widget.isFinished ? _done.forward(from: 0) : _done.value = 0;
  }

  @override
  void dispose() {
    _done.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _done,
    builder: (context, _) {
      final l10n = context.l10n;
      final entry = widget.entry;
      final t = const Interval(0.67, 1).transform(_done.value);
      if (t == 0) return _Counted(widget.progress, widget.style);
      return Opacity(
        opacity: t,
        child: Text(
          widget.done ??
              MediaListStatus.completed.labelFor(l10n, entry.media.type),
          style: widget.style,
        ),
      );
    },
  );
}

class _Counted extends StatelessWidget {
  const _Counted(this.line, this.style);

  final CountedLine line;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (line.before.isNotEmpty) Text(line.before, style: style),
        RollingNumber(line.number, style: style),
        if (line.after.isNotEmpty) Text(line.after, style: style),
      ],
    ),
  );
}
