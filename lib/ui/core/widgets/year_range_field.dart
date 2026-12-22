import 'package:anix/domain/models/year_range.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/year_wheel.dart';
import 'package:flutter/material.dart';

/// A year filter as a [LabeledField]: any year, one year, since a year or
/// between two ("2015 – 2017"), picked on whole-year wheels ([YearWheel]).
class YearRangeField extends StatelessWidget {
  const YearRangeField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;

  /// Null for any year.
  final YearRange? value;
  final int min;
  final int max;
  final ValueChanged<YearRange?> onChanged;

  Future<void> _open(BuildContext context) async {
    final picked = await showModalBottomSheet<_YearResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          _YearSheet(title: label, value: value, min: min, max: max),
    );
    if (picked != null && picked.years != value) onChanged(picked.years);
  }

  @override
  Widget build(BuildContext context) {
    final years = value;
    return LabeledField(
      label: label,
      child: InkWell(
        onTap: () => _open(context),
        child: SizedBox(
          height: LabeledField.boxHeight,
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    years == null
                        ? context.l10n.anyYear
                        : years.isSingle
                        ? '${years.from}'
                        : '${years.from} – ${years.to}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      fontFeatures: AppTheme.tabularFigures,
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

enum _Mode { single, since, between }

/// The year sheet: say first what you want (one year, since a year,
/// between two), then roll only the wheels that needs. The sheet keeps one
/// height in every mode, so the button never moves.
class _YearSheet extends StatefulWidget {
  const _YearSheet({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
  });

  final String title;
  final YearRange? value;
  final int min;
  final int max;

  @override
  State<_YearSheet> createState() => _YearSheetState();
}

class _YearSheetState extends State<_YearSheet> {
  late final int _now = _currentYear(widget.max);
  late var _mode = _modeOf(widget.value);
  late var _from = (widget.value?.from ?? _now).clamp(widget.min, widget.max);
  late var _to = (widget.value?.to ?? _from).clamp(widget.min, widget.max);

  _Mode _modeOf(YearRange? value) {
    if (value == null || value.isSingle) return _Mode.single;
    return value.to == _now ? _Mode.since : _Mode.between;
  }

  YearRange get _picked => switch (_mode) {
    _Mode.single => YearRange.single(_from),
    _Mode.since =>
      _from >= _now ? YearRange.single(_from) : YearRange(_from, _now),
    _Mode.between => YearRange(_from, _to),
  };

  void _setMode(_Mode mode) => setState(() {
    _mode = mode;
    if (mode == _Mode.between && _to < _from) _to = _from;
  });

  Widget _wheel(int value, ValueChanged<int> onChanged, {double width = 140}) =>
      YearWheel(
        value: value,
        min: widget.min,
        max: widget.max,
        width: width,
        onChanged: onChanged,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _YearSheetFrame(
      title: widget.title,
      canClear: widget.value != null,
      onDone: () => Navigator.of(context).pop<_YearResult>((years: _picked)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final (mode, label) in [
                (_Mode.single, l10n.yearSingle),
                (_Mode.since, l10n.yearSince),
                (_Mode.between, l10n.yearBetween),
              ]) ...[
                if (mode != _Mode.single) const SizedBox(width: 8),
                Expanded(
                  child: PillTab(
                    label: label,
                    active: _mode == mode,
                    onTap: () => _setMode(mode),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (_mode != _Mode.between)
            Center(child: _wheel(_from, (y) => setState(() => _from = y)))
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _wheel(
                  _from,
                  width: 124,
                  (y) => setState(() {
                    _from = y;
                    if (_to < y) _to = y;
                  }),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    '–',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
                _wheel(
                  _to,
                  width: 124,
                  (y) => setState(() {
                    _to = y;
                    if (_from > y) _from = y;
                  }),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// What a year sheet pops: the years picked, null for any year.
typedef _YearResult = ({YearRange? years});

/// The frame both year sheets share: handle, title row ("Clear" when
/// [canClear]), the [body] and the "Done" button.
class _YearSheetFrame extends StatelessWidget {
  const _YearSheetFrame({
    required this.title,
    required this.canClear,
    required this.body,
    required this.onDone,
  });

  final String title;
  final bool canClear;
  final Widget body;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 0, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (canClear)
                    TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop<_YearResult>((years: null)),
                      child: Text(l10n.clear),
                    ),
                ],
              ),
            ),
            body,
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onDone,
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
          ],
        ),
      ),
    );
  }
}

/// The current year, the end of "since" and "until today", kept inside
/// [max].
int _currentYear(int max) => DateTime.now().year.clamp(0, max);
