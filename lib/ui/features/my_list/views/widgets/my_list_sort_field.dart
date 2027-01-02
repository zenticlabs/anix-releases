import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_key.dart';
import 'package:flutter/material.dart';

/// The order of the list and, in the same box, which end of it
/// comes first. The key goes under the name when both don't fit in a line
/// (large text).
class MyListSortField extends StatelessWidget {
  const MyListSortField({
    super.key,
    required this.option,
    required this.label,
    required this.isAscending,
    required this.onOpen,
    required this.onTurn,
  });

  final ListSortOption option;

  /// The name of [option].
  final String label;
  final bool isAscending;
  final VoidCallback onOpen;
  final VoidCallback onTurn;

  static const double _keyMargin = 9;

  @override
  Widget build(BuildContext context) {
    final field = MyListFilterField(
      label: context.l10n.sortBy,
      value: label,
      onOpen: onOpen,
    );
    if (!ListSorts.hasDirection(option)) return field;
    return Material(
      color: HorizonColors.control,
      borderRadius: MyListFilterField.radius,
      child: LayoutBuilder(
        builder: (context, constraints) =>
            _needed(context) <= constraints.maxWidth
            ? Row(
                children: [
                  Expanded(child: field),
                  _key(context, isWide: false),
                  const SizedBox(width: _keyMargin),
                ],
              )
            : Column(
                children: [
                  field,
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _keyMargin,
                      0,
                      _keyMargin,
                      _keyMargin,
                    ),
                    child: _key(context, isWide: true),
                  ),
                ],
              ),
      ),
    );
  }

  /// The usual end first.
  List<bool> get _ends {
    final usual = ListSorts.startsAscending(option);
    return [usual, !usual];
  }

  Widget _key(BuildContext context, {required bool isWide}) => MyListKey(
    semanticsLabel: context.l10n.sortOrder,
    background: HorizonColors.page,
    isWide: isWide,
    sides: [
      for (final end in _ends)
        (
          label: option.firstLabel(context.l10n, isAscending: end),
          color: HorizonColors.accent,
          icon: null,
        ),
    ],
    picked: _ends.indexOf(isAscending),
    onPick: (_) => onTurn(),
  );

  double _needed(BuildContext context) {
    double widthOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(fontFamily: AppTheme.fontFamily),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return MyListFilterField.extraWidth +
        widthOf(label, MyListFilterField.valueStyle) +
        MyListKey.extraWidth(2) +
        _keyMargin +
        // Room for rounding.
        2 +
        [
          for (final end in _ends)
            widthOf(
              option.firstLabel(context.l10n, isAscending: end),
              MyListKey.labelStyle,
            ),
        ].reduce((a, b) => a + b);
  }
}
