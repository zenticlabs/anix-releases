import 'dart:math' as math;
import 'dart:ui' show BoxHeightStyle;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// Cuts a [child] taller than [maxHeight], with a "Read more" that shows
/// it whole. In a list, an opened one stays open when scrolled away.
class CollapsibleBox extends StatefulWidget {
  const CollapsibleBox({
    super.key,
    required this.maxHeight,
    required this.child,
  });

  final double maxHeight;
  final Widget child;

  @override
  State<CollapsibleBox> createState() => _CollapsibleBoxState();
}

class _CollapsibleBoxState extends State<CollapsibleBox>
    with AutomaticKeepAliveClientMixin {
  bool _isOpen = false;
  double _hidden = 0;

  /// Where the cut goes, between two lines; null until the text is laid out.
  double? _cut;
  final GlobalKey _content = GlobalKey();

  @override
  bool get wantKeepAlive => _isOpen;

  void _open() {
    setState(() => _isOpen = true);
    updateKeepAlive();
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    final hidden = notification.metrics.maxScrollExtent;
    final cut = hidden > 0 ? _betweenLines() : null;
    if (hidden != _hidden || cut != _cut) {
      setState(() {
        _hidden = hidden;
        _cut = cut;
      });
    }
    // Not a scroll of the page around it.
    return true;
  }

  /// The limit, or the top of the line of text it would cross.
  double _betweenLines() {
    var cut = widget.maxHeight;
    final content = _content.currentContext?.findRenderObject();
    if (content is! RenderBox) return cut;
    void visit(RenderObject object) {
      if (object is RenderParagraph && object.hasSize) {
        final top = object.localToGlobal(Offset.zero, ancestor: content).dy;
        if (top < widget.maxHeight &&
            top + object.size.height > widget.maxHeight) {
          final length = object.text.toPlainText().length;
          for (final line in object.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: length),
            boxHeightStyle: BoxHeightStyle.max,
          )) {
            if (top + line.top < widget.maxHeight &&
                top + line.bottom > widget.maxHeight) {
              cut = math.min(cut, top + line.top);
            }
          }
        }
      }
      object.visitChildren(visit);
    }

    visit(content);
    return cut > 0 ? cut : widget.maxHeight;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isOpen) return widget.child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onMetrics,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: _cut ?? widget.maxHeight),
            child: SingleChildScrollView(
              primary: false,
              physics: const NeverScrollableScrollPhysics(),
              child: KeyedSubtree(key: _content, child: widget.child),
            ),
          ),
        ),
        if (_hidden > 0)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
            ),
            onPressed: _open,
            child: Text(context.l10n.readMore),
          ),
      ],
    );
  }
}
