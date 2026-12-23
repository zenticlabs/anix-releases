import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/pick_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// One choice of a [MultiPickField]: what it filters by, what it reads,
/// and (optional) how many titles have it.
typedef MultiPickOption = ({String value, String label, int? count});

/// What a [MultiPickField] holds: values wanted and values left out.
typedef MultiPicks = ({Set<String> included, Set<String> excluded});

/// The filter pattern for picking several values (genres, formats): a
/// [LabeledField] like [ChoiceField] that sums up the picks on one line and
/// opens a [PickSheetFrame] of [PickRow]s, with a search box when the list
/// is long and each row's count. A tap includes a value; with [allowExclude] a second tap
/// leaves it out (struck through) and a third clears it. Every change
/// reaches [onChanged] at once, so closing the sheet any way keeps it.
class MultiPickField extends StatelessWidget {
  const MultiPickField({
    super.key,
    required this.label,
    required this.options,
    required this.picks,
    required this.onChanged,
    this.allowExclude = false,
    this.searchHint,
  });

  final String label;

  /// In the order the sheet shows them (most common first reads best), after
  /// those already picked.
  final List<MultiPickOption> options;
  final MultiPicks picks;
  final ValueChanged<MultiPicks> onChanged;
  final bool allowExclude;

  /// Hint of the search box, shown when there are many options.
  final String? searchHint;

  /// Options named by their own value (genres), most common first, ties
  /// by name.
  static List<MultiPickOption> byCount(Map<String, int> counts) {
    final values = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });
    return [
      for (final value in values)
        (value: value, label: value, count: counts[value]),
    ];
  }

  String _labelOf(String value) =>
      options.where((o) => o.value == value).firstOrNull?.label ?? value;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final parts = [
      for (final value in picks.included) _labelOf(value),
      for (final value in picks.excluded) l10n.withoutGenre(_labelOf(value)),
    ];
    return LabeledField(
      label: label,
      child: InkWell(
        onTap: () => showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => _MultiPickSheet(
            title: label,
            options: options,
            picks: picks,
            onChanged: onChanged,
            allowExclude: allowExclude,
            searchHint: searchHint,
          ),
        ),
        child: SizedBox(
          height: LabeledField.boxHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    parts.isEmpty ? l10n.all : parts.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const Icon(
                  AppIcons.chevronDown,
                  size: 18,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MultiPickSheet extends StatefulWidget {
  const _MultiPickSheet({
    required this.title,
    required this.options,
    required this.picks,
    required this.onChanged,
    required this.allowExclude,
    this.searchHint,
  });

  final String title;
  final List<MultiPickOption> options;
  final MultiPicks picks;
  final ValueChanged<MultiPicks> onChanged;
  final bool allowExclude;
  final String? searchHint;

  @override
  State<_MultiPickSheet> createState() => _MultiPickSheetState();
}

class _MultiPickSheetState extends State<_MultiPickSheet> {
  late var _included = widget.picks.included;
  late var _excluded = widget.picks.excluded;
  var _query = '';

  /// What was already picked comes first, easy to see and to take out. Set
  /// once: a row never moves under the finger.
  late final List<MultiPickOption> _options = () {
    bool isPicked(MultiPickOption option) =>
        _included.contains(option.value) || _excluded.contains(option.value);
    return [
      ...widget.options.where(isPicked),
      ...widget.options.where((option) => !isPicked(option)),
    ];
  }();

  void _tap(String value) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_included.contains(value)) {
        _included = {..._included}..remove(value);
        if (widget.allowExclude) _excluded = {..._excluded, value};
      } else if (_excluded.contains(value)) {
        _excluded = {..._excluded}..remove(value);
      } else {
        _included = {..._included, value};
      }
    });
    widget.onChanged((included: _included, excluded: _excluded));
  }

  void _clear() {
    setState(() {
      _included = const {};
      _excluded = const {};
    });
    widget.onChanged((included: _included, excluded: _excluded));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final option in _options)
        if (query.isEmpty || option.label.toLowerCase().contains(query)) option,
    ];
    return PickSheetFrame(
      title: widget.title,
      titleAction: _included.isNotEmpty || _excluded.isNotEmpty
          ? TextButton(onPressed: _clear, child: Text(l10n.clear))
          : null,
      onSearch: widget.options.length >= PickSheetFrame.searchFrom
          ? (text) => setState(() => _query = text)
          : null,
      searchHint: widget.searchHint,
      hint: widget.allowExclude ? l10n.pickTapHint : null,
      itemCount: shown.length,
      itemBuilder: (context, i) {
        final option = shown[i];
        return PickRow(
          label: option.label,
          count: option.count,
          excludedHint: l10n.withoutGenre(option.label),
          mark: _included.contains(option.value)
              ? PickMark.picked
              : _excluded.contains(option.value)
              ? PickMark.excluded
              : PickMark.none,
          onTap: () => _tap(option.value),
        );
      },
      bottom: FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          l10n.done,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
