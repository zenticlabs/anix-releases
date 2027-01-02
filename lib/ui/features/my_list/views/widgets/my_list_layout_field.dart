import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_filter_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_key.dart';
import 'package:flutter/material.dart';

/// How the list shows its titles: the layout's name and, in the
/// same box, a key with a drawing of each.
class MyListLayoutField extends StatelessWidget {
  const MyListLayoutField({
    super.key,
    required this.layout,
    required this.onPick,
  });

  final ListViewMode layout;
  final ValueChanged<ListViewMode> onPick;

  static const Map<ListViewMode, MyListGlyph> _icons = {
    ListViewMode.list: MyListGlyph.detailed,
    ListViewMode.compact: MyListGlyph.compact,
    ListViewMode.grid: MyListGlyph.grid,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: HorizonColors.control,
      borderRadius: MyListFilterField.radius,
      child: Row(
        children: [
          Expanded(
            child: MyListFilterField(
              label: l10n.viewModeSection,
              value: layout.label(l10n),
              color: HorizonColors.text,
              onOpen: null,
            ),
          ),
          MyListKey(
            semanticsLabel: l10n.viewModeSection,
            background: HorizonColors.page,
            sides: [
              for (final MapEntry(:key, :value) in _icons.entries)
                (
                  label: key.label(l10n),
                  color: HorizonColors.accent,
                  icon: value,
                ),
            ],
            picked: _icons.keys.toList().indexOf(layout),
            onPick: (i) => onPick(_icons.keys.elementAt(i)),
          ),
          const SizedBox(width: 9),
        ],
      ),
    );
  }
}
