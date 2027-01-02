import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/pick_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/finished_title_tile.dart';
import 'package:flutter/material.dart';

/// Asks which of [entries] to complete, all of them picked at first.
/// [onConfirm] saves the picked ones; if it fails the sheet stays open, with
/// those [stillFinished] says are left.
Future<void> showFinishedTitlesSheet({
  required BuildContext context,
  required List<MediaListEntry> entries,
  required Future<void> Function(List<MediaListEntry> picked) onConfirm,
  required bool Function(MediaListEntry entry) stillFinished,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _FinishedTitlesSheet(
      entries: entries,
      onConfirm: onConfirm,
      stillFinished: stillFinished,
    ),
  );
}

class _FinishedTitlesSheet extends StatefulWidget {
  const _FinishedTitlesSheet({
    required this.entries,
    required this.onConfirm,
    required this.stillFinished,
  });

  final List<MediaListEntry> entries;
  final Future<void> Function(List<MediaListEntry> picked) onConfirm;
  final bool Function(MediaListEntry entry) stillFinished;

  @override
  State<_FinishedTitlesSheet> createState() => _FinishedTitlesSheetState();
}

class _FinishedTitlesSheetState extends State<_FinishedTitlesSheet> {
  static const _perRow = 3;

  late List<MediaListEntry> _entries = widget.entries;

  /// Entries to leave as they are.
  final Set<int> _left = {};
  bool _isSaving = false;

  List<MediaListEntry> get _picked => [
    for (final entry in _entries)
      if (!_left.contains(entry.id)) entry,
  ];

  void _toggle(MediaListEntry entry) => setState(() {
    if (!_left.remove(entry.id)) _left.add(entry.id);
  });

  void _toggleAll() => setState(() {
    if (_left.isNotEmpty) {
      _left.clear();
    } else {
      _left.addAll([for (final entry in _entries) entry.id]);
    }
  });

  Future<void> _confirm() async {
    setState(() => _isSaving = true);
    try {
      await widget.onConfirm(_picked);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
      final entries = _entries.where(widget.stillFinished).toList();
      if (entries.isEmpty) return Navigator.of(context).pop();
      setState(() {
        _entries = entries;
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final picked = _picked;
    return PickSheetFrame(
      title: l10n.finishedLeftSheetTitle,
      titleAction: ConstrainedBox(
        // Leaves room for the title when the text is large.
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width / 2,
        ),
        child: TextButton(
          onPressed: _isSaving ? null : _toggleAll,
          child: Text(_left.isEmpty ? l10n.pickNone : l10n.pickAll),
        ),
      ),
      hint: l10n.finishedLeftSheetHint(
        MediaListStatus.current.labelFor(l10n, _entries.first.media.type),
      ),
      itemCount: (_entries.length / _perRow).ceil(),
      itemBuilder: _row,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (picked.any((entry) => entry.completedAt.isEmpty)) ...[
            const _DateNote(),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: picked.isEmpty || _isSaving ? null : _confirm,
            child: _isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    picked.isEmpty
                        ? l10n.pickAtLeastOne
                        : l10n.finishedLeftConfirm(picked.length),
                    textAlign: TextAlign.center,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, int row) {
    final first = row * _perRow;
    return Padding(
      padding: const EdgeInsets.fromLTRB(3, 4, 3, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = first; i < first + _perRow; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                child: i < _entries.length
                    ? FinishedTitleTile(
                        entry: _entries[i],
                        isPicked: !_left.contains(_entries[i].id),
                        onTap: _isSaving ? null : () => _toggle(_entries[i]),
                      )
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _DateNote extends StatelessWidget {
  const _DateNote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(AppIcons.calendar, size: 17, color: AppTheme.textSecondary),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            context.l10n.finishedLeftSheetNote,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );
}
