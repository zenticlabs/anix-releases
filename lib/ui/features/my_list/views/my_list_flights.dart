import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/list_move.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/title_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_flight.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_tabs.dart';
import 'package:flutter/material.dart';

/// Marks episodes from the list's rows and flies the titles that
/// leave it to the tab of their new list.
mixin MyListFlights<T extends StatefulWidget> on State<T> {
  MyListViewModel get viewModel;
  ListMoves get moves;

  /// The round number the list already celebrates over its titles.
  int? get celebrated;

  /// The lists that have a tab, in their order; null is all of them.
  List<MediaListStatus?> get shownStatuses;

  final tabs = GlobalKey<MyListTabsState>();

  /// The rows whose title may take off.
  final Map<int, MyListSpots> _spots = {};
  final Map<int, ListMilestone> _milestones = {};

  late final StreamSubscription<ListMove> _launches;
  late final StreamSubscription<ListMove> _landings;

  @override
  void initState() {
    super.initState();
    _launches = moves.launches.listen(_launch);
    _landings = moves.landings.listen(_land);
  }

  @override
  void dispose() {
    unawaited(_launches.cancel());
    unawaited(_landings.cancel());
    super.dispose();
  }

  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  Future<void> step(
    MediaListEntry entry,
    MyListSpots spots, {
    bool leaves = true,
  }) async {
    _spots[entry.mediaId] = spots;
    try {
      final milestone = await moves.step(
        entry,
        leaves: leaves,
        still: _isStill,
      );
      _celebrate(entry.mediaId, milestone);
    } catch (e) {
      _showError(e);
    }
  }

  void _celebrate(int mediaId, ListMilestone? milestone) {
    if (!mounted || milestone == null) return;
    if (milestone.kind == ListMilestoneKind.units &&
        milestone.value == celebrated) {
      return;
    }
    // A finished title tells it when it arrives.
    final move = moves.moveOf(mediaId);
    if (move != null && move.isLeaving && move.isFinish) {
      _milestones[mediaId] = milestone;
      return;
    }
    showAppSnackBar(
      context,
      milestone.message(context.l10n),
      type: AppSnackBarType.success,
      pose: SuriPose.cheering,
    );
  }

  /// Opens [entry]'s sheet and saves what was changed there. A title with a
  /// row of its own ([spots]) goes from it to its new list.
  Future<void> edit(MediaListEntry entry, [MyListSpots? spots]) async {
    final still = _isStill;
    final (:edit, :categories, :exit) = await AppRoutes.titleSheet(
      context,
      viewModel.findEntry(entry.mediaId) ?? entry,
    );
    final opensPage = exit == TitleSheetExit.openPage;
    if (opensPage && mounted) {
      unawaited(AppRoutes.mediaDetail(context, entry.media));
    }
    try {
      if (exit == TitleSheetExit.remove) {
        await moves.remove(edit.before, closes: spots != null);
        if (!mounted) return;
        showAppSnackBar(context, context.l10n.removedFromList);
        return;
      }
      if (spots != null) _spots[entry.mediaId] = spots;
      final milestone = await moves.edit(
        edit,
        categories: categories,
        leaves: spots != null && !opensPage,
        still: still,
      );
      _celebrate(entry.mediaId, milestone);
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> start(
    MediaListEntry entry,
    MyListSpots spots, {
    bool leaves = true,
  }) async {
    _spots[entry.mediaId] = spots;
    try {
      await moves.start(entry, leaves: leaves, still: _isStill);
    } catch (e) {
      _showError(e);
    }
  }

  Rect? _placeOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  /// The cover, and the X of a finished title, leave the row for the other
  /// list's tab.
  void _launch(ListMove move) {
    final spots = _spots[move.entry.mediaId];
    final to = tabs.currentState?.reveal(
      shownStatuses.indexOf(move.entry.status),
    );
    if (spots == null || to == null || !mounted) return;
    flyTitle(
      context,
      move,
      cover: _placeOf(spots.cover),
      button: _placeOf(spots.button),
      to: to,
    );
  }

  void _land(ListMove move) {
    if (!mounted) return;
    final l10n = context.l10n;
    final status = move.entry.status;
    final id = move.entry.mediaId;
    _spots.remove(id);
    tabs.currentState?.glow(
      shownStatuses.indexOf(status),
      move.isFinish ? HorizonColors.finish : HorizonColors.accent,
    );
    final milestone = _milestones.remove(id);
    if (!move.isFinish) return;
    showAppSnackBar(
      context,
      milestone?.message(l10n) ??
          l10n.movedTo(
            move.entry.media.title.userPreferred,
            status.labelFor(l10n, move.entry.media.type),
          ),
      type: AppSnackBarType.success,
      actionLabel: l10n.undo,
      onAction: () => unawaited(attempt(moves.takeBackLast(id))),
      pose: SuriPose.cheering,
    );
  }

  Future<void> attempt(Future<void> change) async {
    try {
      await change;
    } catch (e) {
      _showError(e);
    }
  }

  void _showError(Object error) {
    if (!mounted) return;
    showAppSnackBar(
      context,
      context.l10n.errorText(error),
      type: AppSnackBarType.error,
    );
  }
}
