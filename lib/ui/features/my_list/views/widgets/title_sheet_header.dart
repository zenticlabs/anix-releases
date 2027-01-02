import 'dart:math' as math;

import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// The title a sheet is about: its cover and name, which open its page, how
/// long it is and since when it is watched.
class TitleSheetHeader extends StatelessWidget {
  const TitleSheetHeader({
    super.key,
    required this.entry,
    required this.onOpenPage,
  });

  final MediaListEntry entry;
  final VoidCallback onOpenPage;

  // Always as tall as with a name of two lines: "Undo" takes from its width,
  // and nothing under the finger may move when it comes.
  static const double _nameSize = 17;
  static const double _nameHeight = 1.22;
  static const double _factsSize = 12.5;
  static const double _factsHeight = 1.3;

  /// The year only when it isn't this one.
  static String _day(BuildContext context, FuzzyDate date) {
    final locale = Localizations.localeOf(context).toString();
    final day = date.toDateTime()!;
    final isThisYear = day.year == DateTime.now().year;
    if (date.month == null) return '${day.year}';
    if (date.day == null) return DateFormat.yMMM(locale).format(day);
    return (isThisYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale))
        .format(day);
  }

  String _facts(BuildContext context) {
    final l10n = context.l10n;
    final media = entry.media;
    final total = media.totalUnits;
    final isFinished =
        entry.status == MediaListStatus.completed && !entry.completedAt.isEmpty;
    return [
      mediaFormatLabel(l10n, media.format, fallbackType: media.type),
      if (total != null)
        media.type == MediaType.manga
            ? l10n.chaptersCount(total)
            : l10n.seriesEpisodes(total)
      else if (media.isReleasing)
        l10n.releasing,
      if (isFinished)
        l10n.sheetFinishedOn(_day(context, entry.completedAt))
      else if (!entry.startedAt.isEmpty)
        l10n.sinceDate(_day(context, entry.startedAt)),
    ].join('  •  ');
  }

  @override
  Widget build(BuildContext context) {
    final media = entry.media;
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onOpenPage,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: math.max(
            66,
            (scaler.scale(_nameSize) * _nameHeight * 2).ceilToDouble() +
                (scaler.scale(_factsSize) * _factsHeight).ceilToDouble() +
                4,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 42,
                height: 58,
                child: MediaCover(
                  imageUrl: media.bestCover,
                  coverColorHex: media.coverColorHex,
                  decodeWidth: MyListRow.decodeWidth(context),
                  borderRadius: 9,
                  hero: false,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      media.title.userPreferred,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: _nameSize,
                        height: _nameHeight,
                        fontWeight: FontWeight.w700,
                        color: HorizonColors.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        spacing: 3,
                        children: [
                          Text(
                            _facts(context),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: _factsSize,
                              height: _factsHeight,
                              fontWeight: FontWeight.w400,
                              color: HorizonColors.textSoft,
                            ),
                          ),
                          const Icon(
                            AppIcons.chevronRight,
                            size: 14,
                            color: HorizonColors.textDim,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
