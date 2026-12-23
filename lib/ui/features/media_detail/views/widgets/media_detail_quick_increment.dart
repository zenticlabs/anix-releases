import 'dart:async';

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The +1 of a title's page and its undo, offered for a moment.
mixin MediaDetailQuickIncrement<T extends StatefulWidget> on State<T> {
  MyListViewModel get myListViewModel;

  bool _isQuickIncrementing = false;
  bool get isQuickIncrementing => _isQuickIncrementing;

  MediaListEntry? _undoBaseline;
  bool get canUndo => _undoBaseline != null;

  Timer? _undoTimer;

  @override
  void dispose() {
    _undoTimer?.cancel();
    super.dispose();
  }

  void _armInlineUndo(MediaListEntry previous) {
    _undoBaseline ??= previous;
    _undoTimer?.cancel();
    _undoTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      setState(() => _undoBaseline = null);
    });
    if (mounted) setState(() {});
  }

  void _clearInlineUndo() {
    _undoTimer?.cancel();
    _undoTimer = null;
    if (_undoBaseline != null && mounted) {
      setState(() => _undoBaseline = null);
    } else {
      _undoBaseline = null;
    }
  }

  Future<void> handleInlineUndo() async {
    final baseline = _undoBaseline;
    unawaited(HapticFeedback.selectionClick());
    _clearInlineUndo();
    if (baseline == null) return;
    try {
      await myListViewModel.restoreEntry(baseline);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> quickIncrement(MediaListEntry entry) async {
    final total = entry.media.totalUnits;
    if (_isQuickIncrementing || (total != null && entry.progress >= total)) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    final hadBaseline = _undoBaseline != null;
    _armInlineUndo(entry);
    setState(() => _isQuickIncrementing = true);
    final milestoneWatch = ListMilestoneWatch(
      myListViewModel,
      entry.media.type,
    );
    try {
      final updated = await myListViewModel.incrementProgress(entry);
      if (!mounted) return;
      if (updated.progress == entry.progress &&
          updated.status == entry.status &&
          !hadBaseline) {
        _clearInlineUndo();
      }
      if (milestoneWatch.check() case final milestone?) {
        showAppSnackBar(
          context,
          milestone.message(context.l10n),
          type: AppSnackBarType.success,
          pose: SuriPose.cheering,
        );
      }
    } catch (e) {
      if (!hadBaseline) {
        _clearInlineUndo();
      }
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isQuickIncrementing = false);
    }
  }
}
