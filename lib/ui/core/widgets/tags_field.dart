import 'dart:async';

import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/multi_pick_field.dart';
import 'package:flutter/material.dart';

/// The tags of a filter sheet: a [MultiPickField] once [load] answers. They
/// come from AniList when the sheet opens; until then the field waits, and a
/// failed read is tried again with a tap.
class TagsField extends StatefulWidget {
  const TagsField({
    super.key,
    required this.load,
    required this.picks,
    required this.onChanged,
  });

  final Future<List<MultiPickOption>> Function() load;
  final TagFilter picks;
  final ValueChanged<TagFilter> onChanged;

  @override
  State<TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends State<TagsField> {
  List<MultiPickOption>? _options;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final options = await widget.load();
      if (mounted) setState(() => _options = options);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final TagFilter(:included, :excluded) = widget.picks;
    final options = _options;
    if (options != null) {
      final known = {for (final option in options) option.value};
      return MultiPickField(
        label: l10n.mediaTags,
        options: [
          // A pick no title has any more can still be taken out.
          for (final tag in {...included, ...excluded})
            if (!known.contains(tag)) (value: tag, label: tag, count: null),
          ...options,
        ],
        picks: (included: included, excluded: excluded),
        allowExclude: true,
        searchHint: l10n.searchTagsHint,
        onChanged: (picks) => widget.onChanged(
          TagFilter(included: picks.included, excluded: picks.excluded),
        ),
      );
    }
    return LabeledField(
      label: l10n.mediaTags,
      child: InkWell(
        onTap: _failed ? _retry : null,
        child: SizedBox(
          height: LabeledField.boxHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _failed ? l10n.tryAgain : l10n.loadingTags,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                if (_failed)
                  const Icon(
                    AppIcons.refresh,
                    size: 18,
                    color: AppTheme.textSecondary,
                  )
                else
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
