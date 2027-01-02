import 'dart:async';

import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_press.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_round_number.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Something about the list, in the place of the line over its titles: two
/// lines with a cover, or a round number about to be reached.
class MyListMoment extends StatefulWidget {
  const MyListMoment({
    super.key,
    required this.moment,
    required this.enters,
    required this.onTap,
    required this.onRead,
    required this.onLeave,
  });

  final ListMoment moment;

  /// Whether it is new on screen and comes up into its place.
  final bool Function() enters;

  /// Goes to what it is about.
  final ValueChanged<BuildContext> onTap;

  /// It was on screen for [readTime].
  final ValueChanged<ListMoment> onRead;

  /// It is over and was on screen for [overTime].
  final ValueChanged<ListMoment> onLeave;

  static const readTime = Duration(seconds: 3);
  static const overTime = Duration(milliseconds: 4500);

  /// The same column as the rows' buttons.
  static const Size _cover = Size(40, 56);

  @override
  State<MyListMoment> createState() => _MyListMomentState();
}

class _MyListMomentState extends State<MyListMoment> {
  Timer? _reading;
  Timer? _leaving;
  bool _isSeen = false;
  late final bool _enters;

  @override
  void initState() {
    super.initState();
    _enters = widget.enters();
  }

  /// Only what is on screen is read, and nothing leaves unseen.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stop();
    _isSeen =
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!_isSeen) return;
    _reading = Timer(MyListMoment.readTime, () => widget.onRead(widget.moment));
    _waitToLeave();
  }

  @override
  void didUpdateWidget(MyListMoment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moment.isOver == widget.moment.isOver) return;
    _leaving?.cancel();
    _waitToLeave();
  }

  void _waitToLeave() {
    if (!_isSeen || !widget.moment.isOver) return;
    _leaving = Timer(
      MyListMoment.overTime,
      () => widget.onLeave(widget.moment),
    );
  }

  void _stop() {
    _reading?.cancel();
    _leaving?.cancel();
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  /// Its room is there from the start, so nothing under it moves.
  @override
  Widget build(BuildContext context) {
    final content = _content(context);
    final duration = AppMotion.of(context, AppMotion.finish);
    if (!_enters || duration == Duration.zero) return content;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: const Interval(0.25, 1, curve: Curves.easeOutCubic),
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.translate(
          offset: Offset(0, 8 * (1 - shown)),
          child: child,
        ),
      ),
      child: content,
    );
  }

  Widget _content(BuildContext context) {
    final l10n = context.l10n;
    return switch (widget.moment) {
      final RoundNumberMoment moment => MyListRoundNumber(moment),
      NearlyDoneMoment(:final entry, :final left, :final isOver) => _lines(
        isOver ? l10n.momentFinished : l10n.momentToFinish(left),
        entry.media.title.userPreferred,
        entry.media,
        opens: !isOver,
      ),
      StoppedMoment(:final entry, isBack: true) => _lines(
        l10n.momentWelcomeBack,
        entry.media.title.userPreferred,
        entry.media,
        opens: false,
      ),
      StoppedMoment(:final entry) => _lines(
        l10n.momentRemember,
        // The episode first: of a long name the end goes.
        l10n.momentStoppedAt(entry.media.title.userPreferred, entry.progress),
        entry.media,
      ),
      LastMonthMoment(:final month, :final titles, :final hours, :final best) =>
        _lines(
          l10n.momentLastMonth(titles),
          [
            l10n.momentInMonth(
              DateFormat.MMMM(
                Localizations.localeOf(context).toString(),
              ).format(month),
            ),
            if (hours > 0) l10n.momentHoursInAll(hours),
          ].join(', '),
          best,
        ),
      AnniversaryMoment(:final entry, :final years) => _lines(
        l10n.momentAnniversary(years),
        entry.media.title.userPreferred,
        entry.media,
      ),
      LastTitleMoment(:final planned, :final next) => _lines(
        l10n.momentLastTitle,
        l10n.momentPlanned(
          planned,
          MediaListStatus.planning.labelFor(l10n, MediaType.anime),
        ),
        next,
      ),
    };
  }

  Widget _lines(
    String title,
    String detail,
    Media media, {
    bool opens = true,
  }) => Semantics(
    button: opens,
    child: MyListPress(
      isEnabled: opens,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: opens ? () => widget.onTap(context) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, AppMotion.section),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [...previous, ?current],
                  ),
                  child: _text(title, detail, opens: opens),
                ),
              ),
              const SizedBox(width: 16),
              ExcludeSemantics(
                child: MediaCover(
                  imageUrl: media.bestCover,
                  coverColorHex: media.coverColorHex,
                  width: MyListMoment._cover.width,
                  height: MyListMoment._cover.height,
                  borderRadius: 8,
                  hero: false,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  static const _detailStyle = TextStyle(
    fontSize: 13.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: HorizonColors.textSoft,
  );

  Widget _text(String title, String detail, {required bool opens}) => Column(
    key: ValueKey(title),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 17,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: HorizonColors.text,
        ),
      ),
      Row(
        children: [
          Flexible(
            child: Text(
              detail,
              maxLines: isLargeText(context) ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style: _detailStyle,
            ),
          ),
          if (opens)
            const Padding(
              padding: EdgeInsets.only(left: 3),
              child: Icon(
                AppIcons.chevronRight,
                size: 14,
                color: HorizonColors.textDim,
              ),
            ),
        ],
      ),
    ],
  );
}
