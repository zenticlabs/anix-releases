import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/views/widgets/airing_calendar_row.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AiringCalendarView extends StatefulWidget {
  const AiringCalendarView({
    super.key,
    required this.discoverViewModel,
    required this.authViewModel,
    required this.myListViewModel,
  });

  final DiscoverViewModel discoverViewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;

  @override
  State<AiringCalendarView> createState() => _AiringCalendarViewState();
}

class _AiringCalendarViewState extends State<AiringCalendarView> {
  bool _onlyMyList = false;
  int _selectedDayOffset = 0;

  /// When the current day's cards appeared, for their staggered entrance:
  /// reset when the day or filter changes and when the schedule arrives.
  DateTime _shownAt = DateTime.now();
  bool _hadSchedule = false;

  void _showDay(VoidCallback change) {
    setState(() {
      change();
      _shownAt = DateTime.now();
    });
  }

  @override
  void initState() {
    super.initState();
    widget.discoverViewModel.loadAiringSchedule();
  }

  String _dayChipLabel(DateTime day, int offset) {
    if (offset == 0) return context.l10n.today;
    if (offset == 1) return context.l10n.tomorrow;
    final weekdays = [
      context.l10n.weekdayMonShort,
      context.l10n.weekdayTueShort,
      context.l10n.weekdayWedShort,
      context.l10n.weekdayThuShort,
      context.l10n.weekdayFriShort,
      context.l10n.weekdaySatShort,
      context.l10n.weekdaySunShort,
    ];
    return '${weekdays[day.weekday - 1]} ${day.day}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day + i),
    );

    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.discoverViewModel,
        widget.myListViewModel,
      ]),
      builder: (context, _) {
        final vm = widget.discoverViewModel;
        final selectedDay = days[_selectedDayOffset];
        final hasSchedule = vm.airingSchedule.isNotEmpty;
        if (hasSchedule && !_hadSchedule) _shownAt = DateTime.now();
        _hadSchedule = hasSchedule;

        final dayItems = vm.airingSchedule.where((item) {
          final dt = item.episodeInfo.airingDateTime;
          final sameDay =
              dt.year == selectedDay.year &&
              dt.month == selectedDay.month &&
              dt.day == selectedDay.day;
          if (!sameDay) return false;
          if (!_onlyMyList) return true;
          return widget.myListViewModel.findEntry(item.media.id) != null;
        }).toList();

        // Today's next episode(s): their time is in the accent color.
        final nextAiring = _selectedDayOffset != 0
            ? null
            : dayItems
                  .map((item) => item.episodeInfo.airingDateTime)
                  .where((time) => time.isAfter(now))
                  .firstOrNull;

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(
              context.l10n.calendar,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < days.length; i++) ...[
                        if (i > 0) const SizedBox(width: 6),
                        PillTab(
                          label: _dayChipLabel(days[i], i),
                          active: _selectedDayOffset == i,
                          onTap: () {
                            if (_selectedDayOffset == i) return;
                            HapticFeedback.selectionClick();
                            _showDay(() => _selectedDayOffset = i);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.authViewModel.session.isAuthenticated)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: UnderlineTabs(
                      tabs: [
                        UnderlineTab(context.l10n.all),
                        UnderlineTab(context.l10n.calendarOnMyList),
                      ],
                      selectedIndex: _onlyMyList ? 1 : 0,
                      onSelect: (i) => _showDay(() => _onlyMyList = i == 1),
                    ),
                  ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (vm.isLoadingSchedule && vm.airingSchedule.isEmpty) {
                        return const RowListSkeleton(leadingWidth: 46);
                      }
                      if (vm.scheduleError != null &&
                          vm.airingSchedule.isEmpty) {
                        return ErrorEmptyState(
                          pose: SuriPose.forError(vm.scheduleError!),
                          title: context.l10n.calendarLoadError,
                          message: context.l10n.errorText(vm.scheduleError!),
                          actionLabel: context.l10n.tryAgain,
                          onAction: () => vm.loadAiringSchedule(force: true),
                        );
                      }
                      if (dayItems.isEmpty) {
                        return RefreshIndicator(
                          onRefresh: () => vm.loadAiringSchedule(force: true),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            children: [
                              if (vm.scheduleError != null) ...[
                                InlineErrorBanner(
                                  error: vm.scheduleError!,
                                  onRetry: () =>
                                      vm.loadAiringSchedule(force: true),
                                ),
                                const SizedBox(height: 16),
                              ],
                              ErrorEmptyState(
                                pose: SuriPose.emptyCalendar,
                                title: context.l10n.calendarNoFilteredReleases,
                                message: _onlyMyList
                                    ? context.l10n.calendarNothingFromList
                                    : context.l10n.calendarNothingScheduled,
                                actionLabel: context.l10n.refresh,
                                onAction: () =>
                                    vm.loadAiringSchedule(force: true),
                              ),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: [
                          if (vm.scheduleError != null)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: InlineErrorBanner(
                                error: vm.scheduleError!,
                                showsSaved: true,
                                onRetry: () =>
                                    vm.loadAiringSchedule(force: true),
                              ),
                            ),
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: () =>
                                  vm.loadAiringSchedule(force: true),
                              child: ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  24,
                                ),
                                itemCount: dayItems.length,
                                itemBuilder: (context, index) {
                                  final item = dayItems[index];
                                  return StaggeredEntrance(
                                    key: ValueKey(
                                      'airing_${item.media.id}_${item.episodeInfo.episode}',
                                    ),
                                    index: index,
                                    startedAt: _shownAt,
                                    child: AiringCalendarRow(
                                      item: item,
                                      showTime:
                                          index == 0 ||
                                          AiringCalendarRow.timeOf(item) !=
                                              AiringCalendarRow.timeOf(
                                                dayItems[index - 1],
                                              ),
                                      isNext:
                                          nextAiring != null &&
                                          item.episodeInfo.airingDateTime ==
                                              nextAiring,
                                      inMyList:
                                          widget.myListViewModel.findEntry(
                                            item.media.id,
                                          ) !=
                                          null,
                                      onTap: () => AppRoutes.mediaDetail(
                                        context,
                                        item.media,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
