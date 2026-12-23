import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/tab_cover_backdrop.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_extras_header.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_part_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A series of the user's list: every title of it in the order they came out,
/// with the score each got, and the ones still missing.
class SeriesView extends StatefulWidget {
  const SeriesView({
    super.key,
    required this.group,
    required this.groupsViewModel,
    required this.myListViewModel,
  });

  /// As it was when the page opened.
  final SeriesGroup group;
  final SeriesGroupsViewModel groupsViewModel;
  final MyListViewModel myListViewModel;

  @override
  State<SeriesView> createState() => _SeriesViewState();
}

class _SeriesViewState extends State<SeriesView>
    with SingleTickerProviderStateMixin {
  final _listKey = GlobalKey();
  final _saving = <int>{};

  /// More rows than fit a screen under the extras' title: a longer list folds
  /// from here, or most of the motion would happen out of sight.
  static const _foldedRows = 10;

  bool _extrasOpen = false;
  DateTime _extrasOpenedAt = DateTime(0);

  /// How much of the extras shows: 0 closed, 1 open, between while they fold.
  late final AnimationController _extrasFold;
  late final CurvedAnimation _extrasSize;
  final _extrasKey = GlobalKey();

  /// The last one there was: an edit may leave a single completed title.
  late SeriesGroup _group = widget.group;

  SeriesGroup get _latest {
    for (final part in _group.completed) {
      final now = widget.groupsViewModel.groupOf(part.media.id);
      if (now != null) return _group = now;
    }
    return _group;
  }

  Future<void> _plan(SeriesPart part) async {
    final id = part.media.id;
    if (!_saving.add(id)) return;
    setState(() {});
    unawaited(HapticFeedback.lightImpact());
    try {
      final saved = await widget.myListViewModel.saveEntry(
        mediaId: id,
        status: MediaListStatus.planning,
        progress: 0,
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.addedToList(
          seriesPartName(context.l10n, part),
          saved.status.labelFor(context.l10n, saved.media.type),
        ),
        type: AppSnackBarType.success,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    } finally {
      _saving.remove(id);
      if (mounted) setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    // Not on first use: without extras, that would be in [dispose].
    _extrasFold = AnimationController(vsync: this)
      ..addStatusListener((_) => setState(() {}));
    _extrasSize = CurvedAnimation(
      parent: _extrasFold,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _extrasSize.dispose();
    _extrasFold.dispose();
    super.dispose();
  }

  void _toggleExtras() {
    final duration = AppMotion.of(context, AppMotion.progress);
    setState(() => _extrasOpen = !_extrasOpen);
    if (!_extrasOpen) {
      _extrasFold.animateBack(0, duration: duration);
      return;
    }
    if (_extrasFold.isDismissed) {
      // The rows come in one by one instead.
      _extrasOpenedAt = DateTime.now();
      _extrasFold.value = 1;
    } else {
      _extrasFold.animateTo(1, duration: duration);
    }
    // They open below the end of the screen: brings them up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final header = _extrasKey.currentContext;
      if (!mounted || header == null) return;
      unawaited(
        Scrollable.ensureVisible(
          header,
          alignment: 0.2,
          duration: duration,
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  void _openDetails(SeriesPart part) =>
      unawaited(AppRoutes.mediaDetail(context, part.media));

  void _open(SeriesPart part) {
    final entry = part.entry;
    if (entry == null) return _openDetails(part);
    unawaited(
      AppRoutes.editEntry(
        context,
        media: entry.media,
        existingEntry: entry,
        onOpenDetails: () {
          if (mounted) _openDetails(part);
        },
      ),
    );
  }

  List<Widget> _extraRows(List<SeriesPart> extras) {
    if (_extrasFold.isDismissed) return const [];
    if (_extrasFold.isCompleted) {
      return [
        for (final (i, part) in extras.indexed)
          StaggeredEntrance(
            key: ValueKey(('extra', part.media.id)),
            index: i,
            startedAt: _extrasOpenedAt,
            child: _row(part, order: 0),
          ),
      ];
    }
    return [
      SizeTransition(
        sizeFactor: _extrasSize,
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _extrasSize,
          child: Column(
            children: [
              for (final part in extras.take(_foldedRows)) _row(part, order: 0),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _row(SeriesPart part, {required int order, bool isFavorite = false}) =>
      SeriesPartRow(
        key: ValueKey(part.media.id),
        part: part,
        order: order,
        isFavorite: isFavorite,
        onTap: () => _open(part),
        onOpenDetails: () => _openDetails(part),
        onPlan: _saving.contains(part.media.id)
            ? null
            : () => unawaited(_plan(part)),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.groupsViewModel,
    builder: (context, _) {
      final group = _latest;
      final favorite = group.favorite;
      final first = group.completed.first.media;
      return Scaffold(
        // The route paints the page's black, which grows with it.
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: TabCoverBackdrop(
          fadeEndAnchor: _listKey,
          anchorOverlap: HighlightLockup.height,
          picture: SeriesPictureReveal(
            child: TopPicture(url: first.bannerImage ?? first.bestCover),
          ),
          child: SafeArea(
            bottom: false,
            child: ListView(
              key: _listKey,
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                24 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                HighlightLockup(
                  cover: Padding(
                    padding: const EdgeInsets.only(
                      bottom: HighlightLockup.bottomGap,
                    ),
                    child: SeriesSpot(
                      id: SeriesSpots.lead,
                      radius: 14,
                      child: MediaCover(
                        imageUrl: first.bestCover,
                        coverColorHex: first.coverColorHex,
                        width: HighlightLockup.coverSize.width,
                        height: HighlightLockup.coverSize.height,
                      ),
                    ),
                  ),
                  label: seriesCountText(context.l10n, group),
                  title: group.title.userPreferred,
                  footer: _Totals(group: group),
                  wrapText: (text) => SeriesReveal(order: 0, child: text),
                  onTap: () => _openDetails(group.completed.first),
                ),
                for (final (i, part) in group.parts.indexed)
                  _row(
                    part,
                    order: i + 1,
                    isFavorite: part.media.id == favorite?.media.id,
                  ),
                if (group.extras.isNotEmpty)
                  SeriesReveal(
                    order: group.parts.length + 1,
                    child: SeriesExtrasHeader(
                      key: _extrasKey,
                      count: group.extras.length,
                      isOpen: _extrasOpen,
                      onToggle: _toggleExtras,
                    ),
                  ),
                if (group.extras.isNotEmpty) ..._extraRows(group.extras),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Episodes and years on the left, the mean score on the right.
class _Totals extends StatelessWidget {
  const _Totals({required this.group});

  final SeriesGroup group;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = group.completed.first.media.releaseYear;
    final to = group.completed.last.media.releaseYear;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              [
                l10n.seriesEpisodes(group.episodes),
                if (from != null && to != null)
                  from == to ? '$from' : l10n.seriesYears(from, to),
              ].join('\n'),
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          if (group.score > 0) SeriesScore(group.score, fontSize: 21),
        ],
      ),
    );
  }
}
