import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Start/finish date of a list entry inside an [LabeledField]: tap opens the
/// date picker, the × clears it. Partial AniList dates show what they have.
class EntryDateField extends StatelessWidget {
  const EntryDateField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final FuzzyDate date;
  final ValueChanged<FuzzyDate> onChanged;

  /// [date] with the parts it has.
  static String format(BuildContext context, FuzzyDate date) {
    final locale = Localizations.localeOf(context).toString();
    final value = date.toDateTime()!;
    if (date.month == null) return '${date.year}';
    if (date.day == null) return DateFormat.yMMM(locale).format(value);
    return DateFormat.yMMMd(locale).format(value);
  }

  /// Asks for a day, from [date] on; null when none was picked.
  static Future<FuzzyDate?> pick(BuildContext context, FuzzyDate date) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date.toDateTime() ?? now,
      firstDate: DateTime(1940),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    return picked == null ? null : FuzzyDate.fromDateTime(picked);
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await pick(context, date);
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final empty = date.isEmpty;
    return LabeledField(
      label: label,
      child: InkWell(
        onTap: () => _pick(context),
        child: SizedBox(
          height: LabeledField.boxHeight,
          child: Row(
            children: [
              const SizedBox(width: 14),
              const Icon(
                AppIcons.calendar,
                size: 18,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      empty ? '—' : format(context, date),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: empty
                            ? AppTheme.textMuted
                            : AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
              if (empty)
                const SizedBox(width: 12)
              else
                IconButton(
                  onPressed: () => onChanged(FuzzyDate.empty),
                  icon: const Icon(
                    AppIcons.close,
                    size: 18,
                    color: AppTheme.textMuted,
                  ),
                  tooltip: context.l10n.clearDate,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
