import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/edge_fade_scroll.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ProfileActivityHeatmap extends StatefulWidget {
  const ProfileActivityHeatmap({super.key, required this.history});

  final List<ActivityHistoryEntry> history;

  @override
  State<ProfileActivityHeatmap> createState() => _ProfileActivityHeatmapState();
}

class _ProfileActivityHeatmapState extends State<ProfileActivityHeatmap> {
  final ScrollController _scrollController = ScrollController();
  DateTime? _selectedDate;
  int _selectedAmount = 0;

  List<String> get _monthShort => [
    context.l10n.monthJanShort,
    context.l10n.monthFebShort,
    context.l10n.monthMarShort,
    context.l10n.monthAprShort,
    context.l10n.monthMayShort,
    context.l10n.monthJunShort,
    context.l10n.monthJulShort,
    context.l10n.monthAugShort,
    context.l10n.monthSepShort,
    context.l10n.monthOctShort,
    context.l10n.monthNovShort,
    context.l10n.monthDecShort,
  ];

  List<String> get _weekdayShort => [
    context.l10n.weekdayMonShort,
    context.l10n.weekdayTueShort,
    context.l10n.weekdayWedShort,
    context.l10n.weekdayThuShort,
    context.l10n.weekdayFriShort,
    context.l10n.weekdaySatShort,
    context.l10n.weekdaySunShort,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _dayKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String _formatSelectedLabel(DateTime dt, DateTime today) {
    final dayOnly = DateTime(dt.year, dt.month, dt.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final prefix = dayOnly == today
        ? context.l10n.today
        : dayOnly == yesterday
        ? context.l10n.yesterday
        : '${_weekdayShort[(dt.weekday - 1).clamp(0, 6)]}, ${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
    final countText = _selectedAmount == 0
        ? context.l10n.noActivity
        : _selectedAmount == 1
        ? context.l10n.oneActivity
        : context.l10n.activitiesCount(_selectedAmount);
    return '$prefix • $countText';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final byDay = <String, ActivityHistoryEntry>{};
    for (final entry in widget.history) {
      final dt = entry.dateTime;
      byDay[_dayKey(dt)] = entry;
    }

    // Build 22 weeks (154 days) ending at the Sunday of current week.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final daysUntilSunday = DateTime.sunday - today.weekday;
    final endSunday = today.add(Duration(days: daysUntilSunday));
    const totalWeeks = 22;
    const cellSize = 14.0;
    const cellPad = 2.0;
    const colWidth = cellSize + cellPad * 2;
    final startMonday = endSunday.subtract(
      const Duration(days: totalWeeks * 7 - 1),
    );

    Color cellColor(int level, bool isFuture) {
      if (isFuture) return Colors.transparent;
      return switch (level) {
        0 => AppTheme.surfaceCard,
        1 => scheme.primary.withValues(alpha: 0.34),
        2 => scheme.primary.withValues(alpha: 0.65),
        3 => AppTheme.scoreAmber.withValues(alpha: 0.80),
        _ => AppTheme.scoreAmber,
      };
    }

    final totalEntries = widget.history.fold<int>(
      0,
      (sum, e) => sum + e.amount,
    );
    final activeDays = widget.history.where((e) => e.amount > 0).length;

    return SolidBlock(
      header: Row(
        children: [
          Text(
            context.l10n.activityHistory,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: _selectedDate != null
                    ? GestureDetector(
                        key: ValueKey(_dayKey(_selectedDate!)),
                        onTap: () => setState(() => _selectedDate = null),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _selectedAmount > 0
                                ? scheme.primary.withValues(alpha: 0.16)
                                : AppTheme.surfaceCard,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _selectedAmount > 0
                                  ? scheme.primary.withValues(alpha: 0.45)
                                  : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  _formatSelectedLabel(_selectedDate!, today),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: _selectedAmount > 0
                                        ? scheme.primary
                                        : AppTheme.textSecondary,
                                    fontFeatures: AppTheme.tabularFigures,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                AppIcons.close,
                                size: 12,
                                color: _selectedAmount > 0
                                    ? scheme.primary
                                    : AppTheme.textMuted,
                              ),
                            ],
                          ),
                        ),
                      )
                    : Text(
                        key: const ValueKey('summary'),
                        context.l10n.recentActionsCount(totalEntries),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EdgeFadeOverlay(
            fadeColor: AppTheme.surfaceElevated,
            fadeLeft: true,
            fadeRight: false,
            fadeWidth: 16,
            child: RepaintBoundary(
              child: SingleChildScrollView(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(totalWeeks, (weekIdx) {
                        final weekMonday = startMonday.add(
                          Duration(days: weekIdx * 7),
                        );
                        final prevMonday = weekIdx == 0
                            ? null
                            : startMonday.add(
                                Duration(days: (weekIdx - 1) * 7),
                              );
                        final showMonth =
                            prevMonday == null ||
                            weekMonday.month != prevMonday.month;
                        return SizedBox(
                          width: colWidth,
                          child: showMonth
                              ? Text(
                                  _monthShort[weekMonday.month - 1],
                                  maxLines: 1,
                                  overflow: TextOverflow.visible,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textMuted,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        );
                      }),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(totalWeeks, (weekIdx) {
                        return Column(
                          children: List.generate(7, (dayIdx) {
                            final cellDate = startMonday.add(
                              Duration(days: weekIdx * 7 + dayIdx),
                            );
                            final isFuture = cellDate.isAfter(today);
                            final entry = byDay[_dayKey(cellDate)];
                            final level = entry?.level ?? 0;
                            final amount = entry?.amount ?? 0;
                            final isSelected =
                                _selectedDate != null &&
                                _dayKey(_selectedDate!) == _dayKey(cellDate);

                            return GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: isFuture
                                  ? null
                                  : () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        if (isSelected) {
                                          _selectedDate = null;
                                        } else {
                                          _selectedDate = cellDate;
                                          _selectedAmount = amount;
                                        }
                                      });
                                    },
                              child: Padding(
                                padding: const EdgeInsets.all(cellPad),
                                child: Container(
                                  key: ValueKey(
                                    'heatmap_cell_${weekIdx}_$dayIdx',
                                  ),
                                  width: cellSize,
                                  height: cellSize,
                                  decoration: BoxDecoration(
                                    color: cellColor(level, isFuture),
                                    borderRadius: BorderRadius.circular(3.5),
                                    border: isSelected
                                        ? Border.all(
                                            color: Colors.white,
                                            width: 1.6,
                                          )
                                        : null,
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color:
                                                  (amount > 0
                                                          ? scheme.primary
                                                          : Colors.white)
                                                      .withValues(alpha: 0.45),
                                              blurRadius: 6,
                                            ),
                                          ]
                                        : null,
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                activeDays == 1
                    ? context.l10n.oneActiveDayHint
                    : context.l10n.activeDaysHint(activeDays),
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppTheme.textMuted,
                  fontFeatures: AppTheme.tabularFigures,
                ),
              ),
              const Spacer(),
              Text(
                context.l10n.less,
                style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
              ),
              const SizedBox(width: 5),
              for (var lvl = 0; lvl <= 4; lvl++)
                Container(
                  width: 9,
                  height: 9,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: cellColor(lvl, false),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
              const SizedBox(width: 5),
              Text(
                context.l10n.more,
                style: TextStyle(fontSize: 10, color: AppTheme.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
