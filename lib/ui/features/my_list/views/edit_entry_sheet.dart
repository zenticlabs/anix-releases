import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/labeled_field.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/edit_entry_sheet_header.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_advanced_scores.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_more_options.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_number_input_dialog.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_score_editor.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_status_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_stepper_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class EditEntrySheet extends StatefulWidget {
  const EditEntrySheet({
    super.key,
    required this.media,
    required this.myListViewModel,
    this.existingEntry,
    this.scoreFormat = 'POINT_10_DECIMAL',
    this.scoringCategories = const [],
    this.onOpenDetails,
  });

  final Media media;
  final MediaListEntry? existingEntry;
  final MyListViewModel myListViewModel;
  final String scoreFormat;

  /// The advanced scoring categories of this title's list; empty when the
  /// user doesn't score by categories.
  final List<String> scoringCategories;
  final VoidCallback? onOpenDetails;

  /// Suri's reaction to a save: cheers for the milestones it reaches (the
  /// top score first, then finishing the title), a check mark otherwise.
  static SuriPose savePose({
    required MediaListEntry? before,
    required MediaListStatus status,
    required double score,
    required String scoreFormat,
  }) {
    final maxScore = EntryScoreEditor.maxScoreFor(scoreFormat);
    if (score >= maxScore && (before?.score ?? 0) < maxScore) {
      return SuriPose.topScore;
    }
    if (status == MediaListStatus.completed &&
        before?.status != MediaListStatus.completed) {
      return SuriPose.cheering;
    }
    return SuriPose.saved;
  }

  @override
  State<EditEntrySheet> createState() => _EditEntrySheetState();
}

class _EditEntrySheetState extends State<EditEntrySheet> {
  late MediaListStatus _status;
  late int _progress;
  late int _volumes;
  late double _score;
  late int _repeat;
  late bool _isPrivate;
  late FuzzyDate _startedAt;
  late FuzzyDate _completedAt;
  late final TextEditingController _notesController;
  late final Map<String, double> _advanced;

  bool _isSaving = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    final entry = widget.existingEntry;
    _status = entry?.status ?? MediaListStatus.current;
    _progress = entry?.progress ?? 0;
    _volumes = entry?.progressVolumes ?? 0;
    _score = (entry?.score ?? 0).clamp(
      0.0,
      EntryScoreEditor.maxScoreFor(widget.scoreFormat),
    );
    _repeat = entry?.repeat ?? 0;
    _isPrivate = entry?.isPrivate ?? false;
    _startedAt = entry?.startedAt ?? FuzzyDate.empty;
    _completedAt = entry?.completedAt ?? FuzzyDate.empty;
    _notesController = TextEditingController(text: entry?.notes ?? '');
    _advanced = {
      for (final category in widget.scoringCategories)
        category: entry?.advancedScores[category] ?? 0,
    };
  }

  /// A category's score; the overall score follows their average.
  void _setAdvanced(String category, double score) {
    setState(() {
      _advanced[category] = score;
      final overall = AdvancedScoring.overall(
        _advanced.values,
        widget.scoreFormat,
      );
      if (overall > 0) _score = overall;
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _editNumberDialog({
    required String title,
    required int current,
    required int max,
    required ValueChanged<int> onApply,
  }) async {
    final result = await showDialog<num>(
      context: context,
      builder: (_) =>
          EntryNumberInputDialog(title: title, initialValue: current, max: max),
    );
    if (result != null && mounted) {
      onApply(result.round().clamp(0, max));
    }
  }

  /// Sets progress; reaching the total marks the title completed.
  void _setProgress(int value, int? total) {
    setState(() {
      _progress = value.clamp(0, total ?? 9999);
      if (total != null && _progress >= total) {
        _status = MediaListStatus.completed;
      }
      _fillDates();
    });
  }

  /// Like AniList's site: the first progress (or "watching") stamps an empty
  /// start date with today, and completing stamps an empty finish date.
  void _fillDates() {
    final today = FuzzyDate.fromDateTime(DateTime.now());
    final started =
        _progress > 0 ||
        _status == MediaListStatus.current ||
        _status == MediaListStatus.completed;
    if (started && _startedAt.isEmpty) _startedAt = today;
    if (_status == MediaListStatus.completed && _completedAt.isEmpty) {
      _completedAt = today;
    }
  }

  Future<void> _save() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final milestoneWatch = ListMilestoneWatch(
      widget.myListViewModel,
      widget.media.type,
    );
    try {
      await widget.myListViewModel.saveEntry(
        entryId: widget.existingEntry?.id,
        mediaId: widget.media.id,
        status: _status,
        progress: _progress,
        progressVolumes: widget.media.type == MediaType.manga ? _volumes : null,
        score: _score,
        repeat: _repeat,
        notes: _notesController.text.trim(),
        isPrivate: _isPrivate,
        advancedScores: widget.scoringCategories.isEmpty
            ? null
            : [for (final c in widget.scoringCategories) _advanced[c] ?? 0],
        startedAt: _startedAt,
        completedAt: _completedAt,
      );
      if (mounted) {
        final milestone = milestoneWatch.check();
        navigator.pop(true);
        showAppSnackBar(
          context,
          milestone?.message(context.l10n) ??
              context.l10n.savedTitle(widget.media.title.userPreferred),
          type: AppSnackBarType.success,
          messenger: messenger,
          pose: milestone != null
              ? SuriPose.cheering
              : EditEntrySheet.savePose(
                  before: widget.existingEntry,
                  status: _status,
                  score: _score,
                  scoreFormat: widget.scoreFormat,
                ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final entry = widget.existingEntry;
    if (entry == null) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.removeFromListQuestion),
        content: Text(
          context.l10n.removeFromListConfirm(widget.media.title.userPreferred),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await widget.myListViewModel.deleteEntry(entry);
      if (mounted) {
        navigator.pop(true);
        showAppSnackBar(
          context,
          context.l10n.removedFromList,
          messenger: messenger,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final media = widget.media;
    final total = media.totalUnits;
    final maxProgress = total ?? 9999;
    final maxVolumes = media.volumes ?? 9999;
    final isAnime = media.type == MediaType.anime;
    final repeatField = EntryStepperField(
      label: isAnime ? context.l10n.rewatches : context.l10n.rereads,
      value: Text('$_repeat'),
      onDecrement: _repeat > 0 ? () => setState(() => _repeat--) : null,
      onIncrement: _repeat < 99 ? () => setState(() => _repeat++) : null,
    );
    final volumesField = EntryStepperField(
      label: context.l10n.volumesRead,
      value: Text(
        media.volumes != null ? '$_volumes / ${media.volumes}' : '$_volumes',
      ),
      onDecrement: _volumes > 0 ? () => setState(() => _volumes--) : null,
      onIncrement: _volumes < maxVolumes
          ? () => setState(() => _volumes++)
          : null,
      onTapValue: () => _editNumberDialog(
        title: context.l10n.setVolume,
        current: _volumes,
        max: maxVolumes,
        onApply: (v) => setState(() => _volumes = v),
      ),
    );
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EditEntrySheetHeader(
                media: media,
                isSaving: _isSaving,
                onOpenDetails: widget.onOpenDetails == null
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        widget.onOpenDetails!();
                      },
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LabeledFieldRow(
                        left: EntryStatusField(
                          status: _status,
                          mediaType: media.type,
                          onChanged: (next) {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _status = next;
                              if (next == MediaListStatus.completed &&
                                  total != null) {
                                _progress = total;
                              }
                              _fillDates();
                            });
                          },
                        ),
                        right: EntryScoreEditor(
                          scoreFormat: widget.scoreFormat,
                          score: _score,
                          onChanged: (v) => setState(() => _score = v),
                        ),
                      ),
                      if (widget.scoringCategories.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        EntryAdvancedScores(
                          categories: widget.scoringCategories,
                          scores: _advanced,
                          scoreFormat: widget.scoreFormat,
                          onChanged: _setAdvanced,
                        ),
                      ],
                      const SizedBox(height: 16),
                      LabeledFieldRow(
                        left: EntryStepperField(
                          label: isAnime
                              ? context.l10n.episodesWatched
                              : context.l10n.chaptersReadLabel,
                          value: Text(
                            total != null
                                ? '$_progress / $total'
                                : '$_progress',
                          ),
                          onDecrement: _progress > 0
                              ? () => _setProgress(_progress - 1, total)
                              : null,
                          onIncrement: _progress < maxProgress
                              ? () => _setProgress(_progress + 1, total)
                              : null,
                          onTapValue: () => _editNumberDialog(
                            title: isAnime
                                ? context.l10n.setEpisode
                                : context.l10n.setChapter,
                            current: _progress,
                            max: maxProgress,
                            onApply: (v) => _setProgress(v, total),
                          ),
                        ),
                        right: isAnime ? repeatField : volumesField,
                      ),
                      if (!isAnime) ...[
                        const SizedBox(height: 16),
                        LabeledFieldRow(left: repeatField),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        controller: _notesController,
                        minLines: 2,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: context.l10n.personalNotesHint,
                          filled: true,
                          fillColor: AppTheme.surfaceCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      EntryMoreOptions(
                        startedAt: _startedAt,
                        completedAt: _completedAt,
                        isPrivate: _isPrivate,
                        onStartedAtChanged: (d) =>
                            setState(() => _startedAt = d),
                        onCompletedAtChanged: (d) =>
                            setState(() => _completedAt = d),
                        onPrivateChanged: (v) => setState(() => _isPrivate = v),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              if (_error != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: scheme.error.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    context.l10n.errorText(_error!),
                    style: TextStyle(fontSize: 12, color: scheme.error),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                child: Row(
                  children: [
                    if (widget.existingEntry != null) ...[
                      IconButton.outlined(
                        onPressed: _isSaving ? null : _delete,
                        icon: Icon(AppIcons.delete, color: scheme.error),
                        tooltip: context.l10n.removeFromList,
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: FilledButton(
                        onPressed: _isSaving ? null : _save,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(
                                widget.existingEntry == null
                                    ? context.l10n.addToList
                                    : context.l10n.saveChanges,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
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
