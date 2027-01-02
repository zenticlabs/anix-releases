import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/active_filter_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The line over the titles of the list, which leaves with them: what
/// is said about the list, its numbers in white, and beside it the filters in
/// use.
class MyListSummaryRow extends StatelessWidget {
  const MyListSummaryRow({
    super.key,
    required this.summary,
    required this.filters,
    required this.onClear,
  });

  /// Null where the page itself says that there is nothing.
  final String? summary;
  final List<ActiveFilter> filters;
  final VoidCallback onClear;

  static const double _margin = 20;
  static const double _gap = 18;
  static const _style = TextStyle(
    fontSize: 13.5,
    height: 1.35,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: HorizonColors.textSoft,
  );
  static final _number = RegExp(r'\d[\d.,]*');

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return SizedBox(
      height: math.max(44, scaler.scale(18) + 20),
      child: Row(
        children: [
          if (summary case final summary?)
            Flexible(
              // Beside the filters it is short, and keeps its size.
              flex: filters.isEmpty ? 1 : 0,
              child: Padding(
                padding: EdgeInsets.only(
                  left: _margin,
                  right: filters.isEmpty ? _margin : 0,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(_spans(summary), maxLines: 1),
                ),
              ),
            ),
          if (filters.isNotEmpty) Expanded(child: _filters(context)),
        ],
      ),
    );
  }

  TextSpan _spans(String text) {
    final spans = <TextSpan>[];
    var end = 0;
    for (final match in _number.allMatches(text)) {
      spans
        ..add(TextSpan(text: text.substring(end, match.start)))
        ..add(
          TextSpan(
            text: match[0],
            style: const TextStyle(
              color: HorizonColors.text,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      end = match.end;
    }
    return TextSpan(
      style: _style,
      children: [
        ...spans,
        TextSpan(text: text.substring(end)),
      ],
    );
  }

  Widget _filters(BuildContext context) => ListView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.only(
      left: (summary == null ? _margin : _gap) - _gap / 2,
      right: _margin - _gap / 2,
    ),
    children: [
      for (final filter in filters)
        _button(
          label: filter.label,
          hint: context.l10n.removeFilter(filter.label),
          color: filter.color,
          onTap: filter.onRemove,
          canRemove: true,
        ),
      if (filters.length > 1)
        _button(
          label: context.l10n.clear,
          hint: context.l10n.clearFilters,
          color: HorizonColors.textSoft,
          onTap: onClear,
        ),
    ],
  );

  Widget _button({
    required String label,
    required String hint,
    required Color color,
    required VoidCallback onTap,
    bool canRemove = false,
  }) => Semantics(
    button: true,
    label: hint,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: _gap / 2),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                style: _style.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (canRemove)
                Padding(
                  padding: const EdgeInsets.only(left: 3),
                  child: MyListIcon(
                    MyListGlyph.close,
                    size: 17,
                    color: color,
                    line: 1.8,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
