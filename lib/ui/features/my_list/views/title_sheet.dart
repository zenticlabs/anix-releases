import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/my_list/view_models/title_sheet_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sheet_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_count_block.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_duel.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_more_page.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_score_block.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_header.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_sheet_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/title_status_row.dart';
import 'package:flutter/material.dart';

/// How the sheet closed, when not just to keep what was changed.
enum TitleSheetExit { openPage, remove }

enum _Page { title, duel, categories, more }

/// A title of the viewer's lists, to change: its list, how far they are and
/// their score. There is no button to save: the row behind follows at once and
/// what changed is sent when it closes, which pops a [TitleSheetExit] or null.
class TitleSheet extends StatefulWidget {
  const TitleSheet({super.key, required this.viewModel});

  final TitleSheetViewModel viewModel;

  @override
  State<TitleSheet> createState() => _TitleSheetState();
}

class _TitleSheetState extends State<TitleSheet> {
  _Page _page = _Page.title;

  /// The app may not come back from the background.
  late final _lifecycle = AppLifecycleListener(
    onHide: () => unawaited(_vm.saveNow()),
  );

  TitleSheetViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _open(_Page page) => setState(() => _page = page);

  void _exit(TitleSheetExit exit) => Navigator.of(context).pop(exit);

  String get _title => switch (_page) {
    _Page.title => _vm.media.title.userPreferred,
    _Page.duel => context.l10n.duelQuestion,
    _Page.categories => context.l10n.sheetScoreByCategory,
    _Page.more => context.l10n.sheetMore,
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final isFirst = _page == _Page.title;
      return MyListSheetFrame(
        page: _page,
        title: _title,
        onBack: isFirst ? null : () => _open(_Page.title),
        heading: isFirst
            ? TitleSheetHeader(
                entry: _vm.entry,
                onOpenPage: () => _exit(TitleSheetExit.openPage),
              )
            : null,
        action: isFirst && _vm.canUndo
            ? IconButton(
                onPressed: _vm.undo,
                tooltip: context.l10n.undo,
                icon: const Icon(
                  AppIcons.undo,
                  size: 22,
                  color: HorizonColors.accent,
                ),
              )
            : null,
        child: switch (_page) {
          _Page.title => _main(context),
          _Page.duel => TitleDuel(
            media: _vm.media,
            newDuel: _vm.newDuel,
            onUse: (score) {
              _vm.setScore(score);
              _open(_Page.title);
            },
          ),
          _Page.categories => _categories(),
          _Page.more => TitleMorePage(
            viewModel: _vm,
            onRemove: () => _exit(TitleSheetExit.remove),
          ),
        },
      );
    },
  );

  Widget _main(BuildContext context) {
    final l10n = context.l10n;
    final entry = _vm.entry;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: 4, bottom: 20),
      child: Column(
        children: [
          TitleStatusRow(
            status: entry.status,
            type: entry.media.type,
            onChanged: _vm.setStatus,
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: MyListSheetFrame.margin,
            ),
            child: Column(
              spacing: 8,
              children: [
                _units(l10n),
                if (entry.media.type == MediaType.manga) _volumes(l10n),
                TitleScoreBlock(
                  entry: entry,
                  peers: _vm.peers,
                  onChanged: _vm.setScore,
                ),
                if (_vm.canCompare)
                  TitleSheetLink(
                    label: l10n.sheetCompare,
                    onTap: () => _open(_Page.duel),
                  ),
                if (_vm.categories.isNotEmpty)
                  TitleSheetLink(
                    label: l10n.sheetScoreByCategory,
                    onTap: () => _open(_Page.categories),
                  ),
                TitleSheetLink(
                  label: l10n.sheetMore,
                  onTap: () => _open(_Page.more),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _units(AppLocalizations l10n) {
    final entry = _vm.entry;
    final isManga = entry.media.type == MediaType.manga;
    final total = entry.media.totalUnits;
    final left = total == null ? 0 : ListTime.unitsLeft(entry);
    return TitleCountBlock(
      value: entry.progress.toDouble(),
      total: total,
      max: (total ?? 9999).toDouble(),
      meaning: total == null
          ? (isManga ? l10n.chaptersReadLabel : l10n.episodesWatched)
          : left == 0
          ? (isManga ? l10n.sheetAllRead : l10n.sheetAllWatched)
          : isManga
          ? l10n.listChaptersLeft(left)
          : l10n.listEpisodesLeft(left),
      dialogTitle: isManga ? l10n.setChapter : l10n.setEpisode,
      onChanged: (value) => _vm.setProgress(value.round()),
    );
  }

  Widget _volumes(AppLocalizations l10n) {
    final entry = _vm.entry;
    final total = entry.media.volumes;
    return TitleCountBlock(
      value: entry.progressVolumes.toDouble(),
      total: total,
      max: (total ?? 9999).toDouble(),
      meaning: l10n.volumesRead,
      dialogTitle: l10n.setVolume,
      onChanged: (value) => _vm.setVolumes(value.round()),
    );
  }

  Widget _categories() {
    final steps = _vm.steps;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        spacing: 8,
        children: [
          for (final category in _vm.categories)
            if (_vm.entry.advancedScores[category] ?? 0.0 case final score)
              TitleCountBlock(
                value: score,
                label: score == 0 ? '–' : formatOwnScore(score),
                meaning: category,
                dialogTitle: category,
                max: steps.max,
                step: steps.step,
                isDecimal: steps.format == 'POINT_10_DECIMAL',
                onChanged: (value) => _vm.setCategoryScore(category, value),
              ),
        ],
      ),
    );
  }
}
