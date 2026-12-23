import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Thousands-grouped integer in the app's language ("4,345" / "4.345").
String formatStatsInt(AppLocalizations l10n, int value) =>
    NumberFormat.decimalPattern(l10n.localeName).format(value);

/// [formatStatsInt], shortened from 10,000 on ("316K"), for narrow places.
String formatStatsShort(AppLocalizations l10n, int value) => value < 10000
    ? formatStatsInt(l10n, value)
    : NumberFormat.compact(locale: l10n.localeName).format(value);

String formatStatsHours(AppLocalizations l10n, int minutes) {
  if (minutes <= 0) return '0h';
  final hours = minutes / 60.0;
  if (hours < 10.0) {
    return '${NumberFormat('0.0', l10n.localeName).format(hours)}h';
  }
  return '${formatStatsInt(l10n, hours.round())}h';
}

Color statsStatusColorForApi(String status, ColorScheme scheme) {
  return switch (status) {
    'COMPLETED' => const Color(0xFF4ADE80),
    'CURRENT' => scheme.primary,
    'REPEATING' => const Color(0xFF22D3EE),
    'PAUSED' => AppTheme.scoreAmber,
    'DROPPED' => const Color(0xFFE5484D),
    'PLANNING' => const Color(0xFFA855F7),
    _ => AppTheme.textSecondary,
  };
}

Color statsStatusColor(MediaListStatus status, ColorScheme scheme) =>
    statsStatusColorForApi(status.apiValue, scheme);

String statsStatusLabelForApi(
  AppLocalizations l10n,
  String status,
  MediaType type,
) {
  final known = MediaListStatus.values.where((s) => s.apiValue == status);
  return known.isEmpty ? status : known.first.labelFor(l10n, type);
}
