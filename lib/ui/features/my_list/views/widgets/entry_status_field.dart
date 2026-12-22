import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:flutter/material.dart';

/// List status of the entry editor as a [ChoiceField].
class EntryStatusField extends StatelessWidget {
  const EntryStatusField({
    super.key,
    required this.status,
    required this.mediaType,
    required this.onChanged,
  });

  static const _order = [
    MediaListStatus.current,
    MediaListStatus.planning,
    MediaListStatus.completed,
    MediaListStatus.repeating,
    MediaListStatus.paused,
    MediaListStatus.dropped,
  ];

  final MediaListStatus status;
  final MediaType mediaType;
  final ValueChanged<MediaListStatus> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChoiceField<MediaListStatus>(
      label: l10n.status,
      value: status,
      options: [
        for (final s in _order) (value: s, label: s.labelFor(l10n, mediaType)),
      ],
      onChanged: onChanged,
    );
  }
}
