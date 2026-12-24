import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:flutter/material.dart';

/// Cards or covers, in the filters of a list.
class ListLayoutField extends StatelessWidget {
  const ListLayoutField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ListViewMode value;
  final ValueChanged<ListViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceField<ListViewMode>(
      label: l10n.viewModeSection,
      value: value,
      leading: Icon(
        value == ListViewMode.list ? AppIcons.viewCards : AppIcons.viewGrid,
        size: 17,
        color: AppTheme.textSecondary,
      ),
      options: [
        for (final mode in ListViewMode.values)
          (value: mode, label: mode.label(l10n)),
      ],
      onChanged: onChanged,
    );
  }
}
