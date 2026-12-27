import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_option_row.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Writes AniX's own answer and, where there are [choices], says how far the
/// thread is, from [progress]; whether it was sent.
Future<bool> showAniXTeamAnswer(
  BuildContext context, {
  required AniXThreadType type,
  required String sendLabel,
  required String draft,
  required ValueChanged<String> keepDraft,
  required Future<void> Function(String text, AniXProgress? progress) send,
  List<AniXProgress> choices = const [],
  AniXProgress progress = AniXProgress.received,
}) async {
  final sent = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TeamAnswerSheet(
      type: type,
      sendLabel: sendLabel,
      draft: draft,
      keepDraft: keepDraft,
      send: send,
      choices: choices,
      progress: progress,
    ),
  );
  return sent ?? false;
}

class _TeamAnswerSheet extends StatefulWidget {
  const _TeamAnswerSheet({
    required this.type,
    required this.sendLabel,
    required this.draft,
    required this.keepDraft,
    required this.send,
    required this.choices,
    required this.progress,
  });

  final AniXThreadType type;
  final String sendLabel;
  final String draft;
  final ValueChanged<String> keepDraft;
  final Future<void> Function(String text, AniXProgress? progress) send;
  final List<AniXProgress> choices;
  final AniXProgress progress;

  @override
  State<_TeamAnswerSheet> createState() => _TeamAnswerSheetState();
}

class _TeamAnswerSheetState extends State<_TeamAnswerSheet> {
  late final _controller = TextEditingController(text: widget.draft);
  late AniXProgress _progress = widget.progress;
  bool _isSending = false;
  Object? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _error = null;
      _isSending = true;
    });
    try {
      await widget.send(text, widget.choices.isEmpty ? null : _progress);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
              child: Row(
                children: [
                  const AniXLogo(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.aniXAnswerAs,
                      style: AppTheme.sectionTitleStyle,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _field(context),
                    if (widget.choices.isNotEmpty) _steps(context),
                  ],
                ),
              ),
            ),
            if (_error case final error?)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
                child: Text(
                  l10n.errorText(error),
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => FilledButton(
                  onPressed: value.text.trim().isEmpty || _isSending
                      ? null
                      : _send,
                  child: Text(widget.sendLabel, textAlign: TextAlign.center),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context) => TextField(
    controller: _controller,
    enabled: !_isSending,
    // The steps come first on screen; without them it is only to write.
    autofocus: widget.choices.isEmpty,
    minLines: 3,
    maxLines: 9,
    textCapitalization: TextCapitalization.sentences,
    inputFormatters: [LengthLimitingTextInputFormatter(AniXDraft.textLimit)],
    onChanged: widget.keepDraft,
    style: const TextStyle(
      fontSize: 15,
      height: 1.5,
      color: AppTheme.textReading,
    ),
    decoration: InputDecoration(
      hintText: context.l10n.replyWriteHint,
      filled: false,
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      disabledBorder: InputBorder.none,
      contentPadding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
    ),
  );

  Widget _steps(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          child: Text(
            context.l10n.aniXProgress,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        for (final step in widget.choices)
          AniXOptionRow(
            label: step.label(context.l10n, widget.type),
            color: AniXState.colorOf(step),
            isSelected: step == _progress,
            onTap: _isSending ? null : () => setState(() => _progress = step),
          ),
      ],
    ),
  );
}
