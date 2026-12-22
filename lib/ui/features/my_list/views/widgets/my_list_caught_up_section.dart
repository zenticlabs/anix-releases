import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/balanced_text.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The titles caught up with their airing, as an agenda: one heading per day
/// of their next episode ("Today", "Saturday, 19"), then a row per title with
/// its cover, name, episode and time. Quieter than the cards above it on
/// purpose: nothing here can be watched yet. [entries] come sorted by next
/// airing; those without a date go last, under their own heading.
class MyListCaughtUpSection extends StatelessWidget {
  const MyListCaughtUpSection({
    super.key,
    required this.title,
    required this.entries,
    required this.onEdit,
    required this.onOpenDetails,
    this.now,
  });

  final String title;
  final List<MediaListEntry> entries;
  final ValueChanged<MediaListEntry> onEdit;
  final ValueChanged<MediaListEntry> onOpenDetails;

  /// The current time; tests pin it.
  final DateTime? now;

  static const _coverWidth = 42.0;
  static const _coverHeight = 60.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final today = _dayOf(now ?? DateTime.now());
    final days = <DateTime?, List<MediaListEntry>>{};
    for (final entry in entries) {
      final at = entry.media.nextAiringEpisode?.airingDateTime;
      days.putIfAbsent(at == null ? null : _dayOf(at), () => []).add(entry);
    }
    final undated = days.remove(null);

    String heading(DateTime day) {
      final offset = day.difference(today).inDays;
      final text = switch (offset) {
        <= 0 => l10n.today,
        1 => l10n.tomorrow,
        < 7 => '${DateFormat.EEEE(locale).format(day)}, ${day.day}',
        _ => DateFormat.MMMMEEEEd(locale).format(day),
      };
      return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
    }

    final groups = [
      for (final MapEntry(key: day, value: rows) in days.entries)
        (heading: heading(day!), isToday: !day.isAfter(today), rows: rows),
      if (undated != null)
        (heading: l10n.airingDateUnknown, isToday: false, rows: undated),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppTheme.sectionTitleStyle),
        for (final (i, group) in groups.indexed) ...[
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 8 : 14, bottom: 2),
            child: Text(
              group.heading,
              style: TextStyle(
                fontSize: 13,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: group.isToday
                    ? AppTheme.airingGreen
                    : AppTheme.textSecondary,
              ),
            ),
          ),
          for (final (j, entry) in group.rows.indexed) ...[
            if (j > 0) const Divider(height: 1, color: AppTheme.borderSubtle),
            _row(context, entry, locale),
          ],
        ],
      ],
    );
  }

  Widget _row(BuildContext context, MediaListEntry entry, String locale) {
    final l10n = context.l10n;
    final next = entry.media.nextAiringEpisode;
    final detail = next == null
        ? entry.media.formatLabel(l10n)
        : '${l10n.episodeShort(next.episode)} · '
              '${DateFormat.Hm(locale).format(next.airingDateTime)}';
    return InkWell(
      onTap: () => onEdit(entry),
      onLongPress: () => onOpenDetails(entry),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            GestureDetector(
              onTap: () => onOpenDetails(entry),
              child: MediaCover(
                imageUrl: entry.media.bestCover,
                coverColorHex: entry.media.coverColorHex,
                width: _coverWidth,
                height: _coverHeight,
                borderRadius: 8,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: _coverHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BalancedText(
                      entry.media.title.userPreferred,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (detail.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        detail,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The calendar day, in UTC so that days are always 24 hours apart.
  static DateTime _dayOf(DateTime time) =>
      DateTime.utc(time.year, time.month, time.day);
}
