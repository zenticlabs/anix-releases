import 'dart:async';

import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/pill_row.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Writes an announcement as AniX, in one or more of the app's languages, or
/// [corrects] one. Pops true once published; what was written of a new one
/// stays in the ViewModel until then.
class AniXAnnounceSheet extends StatefulWidget {
  const AniXAnnounceSheet({super.key, required this.viewModel, this.corrects});

  final AniXForumViewModel viewModel;
  final AniXAnnouncement? corrects;

  @override
  State<AniXAnnounceSheet> createState() => _AniXAnnounceSheetState();
}

class _AniXAnnounceSheetState extends State<AniXAnnounceSheet> {
  static const _languages = AniXAnnouncement.languages;

  static String _nameOf(AppLocalizations l10n, String language) =>
      switch (language) {
        'pt' => l10n.languagePortuguese,
        'es' => l10n.languageSpanish,
        _ => l10n.languageEnglish,
      };

  late final Map<String, AniXAnnouncementText> _texts = {
    ...widget.corrects?.texts ?? widget.viewModel.announcementDraft,
  };
  late String _language = _languages.firstWhere(
    _texts.containsKey,
    orElse: () => _languages.first,
  );
  final _title = TextEditingController();
  final _text = TextEditingController();
  bool _isSending = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  void _fill() {
    _title.text = _texts[_language]?.title ?? '';
    _text.text = _texts[_language]?.text ?? '';
  }

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _pick(int index) => setState(() {
    _language = _languages[index];
    _fill();
  });

  void _keep() {
    final text = AniXAnnouncementText(title: _title.text, text: _text.text);
    setState(
      () => text.isEmpty ? _texts.remove(_language) : _texts[_language] = text,
    );
    if (widget.corrects == null) {
      widget.viewModel.keepAnnouncementDraft({..._texts});
    }
  }

  /// A language begun and not finished.
  String? get _unfinished =>
      _languages.where((one) => _texts[one]?.isWhole == false).firstOrNull;

  bool get _canPublish =>
      _texts.isNotEmpty && _unfinished == null && !_isSending;

  Future<void> _publish() async {
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      await widget.viewModel.announce(_texts, corrects: widget.corrects);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isNew = widget.corrects == null;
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
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                spacing: 10,
                children: [
                  const AniXLogo(),
                  Expanded(
                    child: Text(
                      isNew ? l10n.aniXAnnounceNew : l10n.aniXAnnounceCorrect,
                      style: AppTheme.sectionTitleStyle,
                    ),
                  ),
                ],
              ),
            ),
            IgnorePointer(
              ignoring: _isSending,
              child: PillRow(
                labels: [for (final one in _languages) _nameOf(l10n, one)],
                selected: _languages.indexOf(_language),
                onSelect: _pick,
              ),
            ),
            Flexible(child: SingleChildScrollView(child: _fields(context))),
            _foot(context, isNew: isNew),
          ],
        ),
      ),
    );
  }

  Widget _fields(BuildContext context) => Column(
    children: [
      TextField(
        controller: _title,
        enabled: !_isSending,
        minLines: 1,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.next,
        inputFormatters: [
          FilteringTextInputFormatter.singleLineFormatter,
          LengthLimitingTextInputFormatter(AniXDraft.titleLimit),
        ],
        onChanged: (_) => _keep(),
        style: AppTheme.tabTitleStyle.copyWith(fontSize: 20, height: 1.3),
        decoration: _plain(context.l10n.aniXTitleHint),
      ),
      TextField(
        controller: _text,
        enabled: !_isSending,
        minLines: 4,
        maxLines: 9,
        textCapitalization: TextCapitalization.sentences,
        inputFormatters: [
          LengthLimitingTextInputFormatter(AniXDraft.textLimit),
        ],
        onChanged: (_) => _keep(),
        style: const TextStyle(
          fontSize: 15,
          height: 1.5,
          color: AppTheme.textReading,
        ),
        decoration: _plain(context.l10n.aniXTextHint),
      ),
    ],
  );

  InputDecoration _plain(String hint) => InputDecoration(
    hintText: hint,
    filled: false,
    border: InputBorder.none,
    enabledBorder: InputBorder.none,
    focusedBorder: InputBorder.none,
    disabledBorder: InputBorder.none,
    contentPadding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
  );

  Widget _foot(BuildContext context, {required bool isNew}) {
    final l10n = context.l10n;
    final error = _error;
    final unfinished = _unfinished;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              error != null
                  ? l10n.errorText(error)
                  : unfinished != null
                  ? l10n.aniXAnnounceMissing(_nameOf(l10n, unfinished))
                  : isNew
                  ? l10n.aniXAnnounceNote
                  : l10n.aniXAnnounceCorrectNote,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: error == null
                    ? AppTheme.textSecondary
                    : Theme.of(context).colorScheme.error,
              ),
            ),
          ),
          FilledButton(
            onPressed: _canPublish ? _publish : null,
            child: _isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.aniXAnnouncePublish, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
