import 'package:anix/ui/core/l10n/l10n.dart';

/// How long ago something happened, as the headings of a dated list
/// (activity, notifications).
enum RecencyPeriod {
  thisWeek,
  lastWeek,
  earlier;

  static RecencyPeriod of(DateTime date, DateTime now) {
    final days = now.difference(date).inDays;
    if (days < 7) return thisWeek;
    return days < 14 ? lastWeek : earlier;
  }

  String label(AppLocalizations l10n) => switch (this) {
    thisWeek => l10n.activityThisWeek,
    lastWeek => l10n.activityLastWeek,
    earlier => l10n.activityEarlier,
  };
}
