import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/options_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_status_field.dart';
import 'package:flutter/material.dart';

/// What was tapped: a list, or everything about the entry when null.
typedef EntryStatusChoice = ({MediaListStatus? status});

/// The lists a title can be in, and the way to its whole form.
Future<EntryStatusChoice?> showEntryStatusSheet(
  BuildContext context, {
  required MediaType type,
  MediaListStatus? current,
}) {
  final l10n = context.l10n;
  return showOptionsSheet<EntryStatusChoice>(
    context,
    title: current == null ? l10n.addToList : '',
    selected: current == null ? null : (status: current),
    options: [
      for (final status in EntryStatusField.order)
        (
          value: (status: status),
          icon: listStatusIcon(status),
          label: status.labelFor(l10n, type),
          hint: '',
        ),
      (
        value: (status: null),
        icon: AppIcons.edit,
        label: l10n.entryEditAll,
        hint: current == null ? '' : l10n.entryEditAllHint,
      ),
    ],
  );
}
