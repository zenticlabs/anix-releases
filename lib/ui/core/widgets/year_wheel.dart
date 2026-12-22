import 'dart:async';

import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A rolling wheel of whole years from [min] to [max], the picked one on a
/// tinted band. A [value] changed from outside turns the wheel to it.
class YearWheel extends StatefulWidget {
  const YearWheel({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.width = 140,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final double width;

  static const itemExtent = 44.0;

  /// The wheel shows five rows: the year and two on each side.
  static const height = itemExtent * 5;

  @override
  State<YearWheel> createState() => _YearWheelState();
}

class _YearWheelState extends State<YearWheel> {
  late final _wheel = FixedExtentScrollController(
    initialItem: _item(widget.value),
  );

  /// True while the wheel turns to a [YearWheel.value] set from outside:
  /// the years it passes are not picks.
  var _turning = false;

  int _item(int year) => year.clamp(widget.min, widget.max) - widget.min;

  @override
  void didUpdateWidget(YearWheel old) {
    super.didUpdateWidget(old);
    if (!_wheel.hasClients) return;
    final target = _item(widget.value);
    if (target != _wheel.selectedItem) {
      _turning = true;
      unawaited(
        _wheel
            .animateToItem(
              target,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            )
            .whenComplete(() => _turning = false),
      );
    }
  }

  @override
  void dispose() {
    _wheel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: widget.width,
      height: YearWheel.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: YearWheel.itemExtent,
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _wheel,
            itemExtent: YearWheel.itemExtent,
            diameterRatio: 1.6,
            overAndUnderCenterOpacity: 0.4,
            physics: const FixedExtentScrollPhysics(),
            onSelectedItemChanged: (item) {
              if (_turning) return;
              unawaited(HapticFeedback.selectionClick());
              final year = widget.min + item;
              if (year != widget.value) widget.onChanged(year);
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.max - widget.min + 1,
              builder: (context, item) => Center(
                child: Text(
                  '${widget.min + item}',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
