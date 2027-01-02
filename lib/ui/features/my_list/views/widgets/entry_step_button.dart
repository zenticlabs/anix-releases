import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_progress_ring.dart';
import 'package:flutter/material.dart';

/// The progress ring whose plus marks the next episode or chapter, and turns
/// into a check for a moment.
class EntryStepButton extends StatefulWidget {
  const EntryStepButton({super.key, required this.entry, required this.onTap});

  final MediaListEntry entry;

  /// Null while there is nothing to mark (caught up): the plus is dimmed.
  final VoidCallback? onTap;

  @override
  State<EntryStepButton> createState() => _EntryStepButtonState();
}

class _EntryStepButtonState extends State<EntryStepButton> {
  static const _checkTime = Duration(milliseconds: 900);

  Timer? _timer;
  bool _isDone = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _step() {
    final onTap = widget.onTap;
    if (onTap == null) return;
    _timer?.cancel();
    _timer = Timer(_checkTime, () => setState(() => _isDone = false));
    setState(() => _isDone = true);
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.entry.media.type == MediaType.manga
          ? l10n.markNextChapter
          : l10n.markNextEpisode,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _step : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.3,
          child: EntryProgressRing(
            isDone: _isDone,
            progress: widget.entry.progressRatio ?? 0,
          ),
        ),
      ),
    );
  }
}
