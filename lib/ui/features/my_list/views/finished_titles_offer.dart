import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/finished_titles_sheet.dart';
import 'package:flutter/material.dart';

/// Completes the [finished] titles left in the list being watched: one at
/// once; several are asked about first.
Future<void> completeFinishedTitles(
  BuildContext context,
  MyListViewModel viewModel,
  List<MediaListEntry> finished,
) async {
  if (finished.length > 1) {
    return showFinishedTitlesSheet(
      context: context,
      entries: finished,
      stillFinished: (entry) =>
          viewModel.findEntry(entry.mediaId)?.isLeftFinished ?? false,
      onConfirm: (picked) =>
          _complete(context, viewModel, picked, offered: finished),
    );
  }
  try {
    await _complete(context, viewModel, finished, offered: finished);
  } catch (e) {
    if (context.mounted) _showError(context, e);
  }
}

/// Completes [picked]; the rest of the [offered] titles stay where they are
/// and aren't offered again.
Future<void> _complete(
  BuildContext context,
  MyListViewModel viewModel,
  List<MediaListEntry> picked, {
  required List<MediaListEntry> offered,
}) async {
  final type = offered.first.media.type;
  final milestoneWatch = ListMilestoneWatch(viewModel, type);
  final before = await viewModel.completeTitles(picked);
  viewModel.keepWatching(offered.where((entry) => !picked.contains(entry)));
  if (!context.mounted || before.isEmpty) return;
  final l10n = context.l10n;
  final completed = MediaListStatus.completed.labelFor(l10n, type);
  showAppSnackBar(
    context,
    milestoneWatch.check()?.message(l10n) ??
        (before.length == 1
            ? l10n.movedTo(before.single.media.title.userPreferred, completed)
            : l10n.titlesMovedTo(before.length, completed)),
    type: AppSnackBarType.success,
    actionLabel: l10n.undo,
    onAction: () async {
      try {
        await viewModel.undoCompletion(before);
      } catch (e) {
        if (context.mounted) _showError(context, e);
      }
    },
    pose: SuriPose.cheering,
  );
}

void _showError(BuildContext context, Object error) => showAppSnackBar(
  context,
  context.l10n.errorText(error),
  type: AppSnackBarType.error,
);
