import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_options_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_type_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Writes a new thread for AniX's forum: first what it is about, unless
/// [type] says it, then the text. Pops the new thread's id once sent; what
/// was written stays in the ViewModel until then.
class AniXWriteSheet extends StatefulWidget {
  const AniXWriteSheet({
    super.key,
    required this.viewModel,
    required this.ensureTermsAccepted,
    this.type,
  });

  final AniXForumViewModel viewModel;
  final Future<bool> Function(BuildContext context) ensureTermsAccepted;
  final AniXThreadType? type;

  @override
  State<AniXWriteSheet> createState() => _AniXWriteSheetState();
}

class _AniXWriteSheetState extends State<AniXWriteSheet> {
  late AniXDraft _draft = widget.viewModel.draft.copyWith(type: widget.type);
  late bool _asksType = widget.type == null;
  late final _title = TextEditingController(text: _draft.title);
  late final _text = TextEditingController(text: _draft.text);
  Object? _error;

  void _change(AniXDraft draft) {
    widget.viewModel.keepDraft(draft);
    setState(() => _draft = draft);
  }

  @override
  void dispose() {
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickAudience() async {
    final l10n = context.l10n;
    final isPrivate = await showAniXOptions<bool>(
      context,
      title: l10n.aniXWhoSees,
      selected: _draft.isPrivate,
      options: [
        (
          value: false,
          icon: AppIcons.public,
          label: l10n.aniXEveryone,
          hint: l10n.aniXEveryoneHint,
        ),
        (
          value: true,
          icon: AppIcons.lock,
          label: l10n.aniXOnlyAniX,
          hint: l10n.aniXOnlyAniXHint,
        ),
      ],
    );
    if (isPrivate != null && mounted) {
      _change(_draft.copyWith(isPrivate: isPrivate));
    }
  }

  Future<void> _send() async {
    if (!_draft.canSend || widget.viewModel.isSending) return;
    if (!await widget.ensureTermsAccepted(context) || !mounted) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() => _error = null);
    widget.viewModel.keepDraft(_draft);
    try {
      final id = await widget.viewModel.send();
      if (id != null && mounted) Navigator.of(context).pop(id);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            const SheetDragHandle(),
            ...(_asksType ? _types(context) : _writing(context)),
          ],
        ),
      ),
    ),
  );

  List<Widget> _types(BuildContext context) {
    final l10n = context.l10n;
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        child: Text(l10n.aniXAskType, style: AppTheme.sectionTitleStyle),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: AniXTypeGrid(
            tileOf: (type, {required isWide}) => AniXTypeTile(
              type: type,
              label: type.label(l10n),
              isWide: isWide,
              hint: switch (type) {
                AniXThreadType.suggestion => l10n.aniXSuggestionHint,
                AniXThreadType.problem => l10n.aniXProblemHint,
                AniXThreadType.question => l10n.aniXQuestionHint,
                AniXThreadType.criticism => l10n.aniXCriticismHint,
                AniXThreadType.other => '',
              },
              onTap: () {
                _asksType = false;
                _change(_draft.copyWith(type: type));
              },
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _writing(BuildContext context) {
    final l10n = context.l10n;
    final canGoBack = widget.type == null;
    final isSending = widget.viewModel.isSending;
    return [
      Padding(
        padding: EdgeInsets.fromLTRB(canGoBack ? 8 : 20, 6, 20, 0),
        child: Row(
          children: [
            if (canGoBack)
              IconButton(
                onPressed: isSending
                    ? null
                    : () => setState(() => _asksType = true),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(AppIcons.chevronLeft, size: 20),
              ),
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.centerLeft,
                child: Text(
                  _draft.type.label(l10n),
                  style: AppTheme.sectionTitleStyle,
                ),
              ),
            ),
          ],
        ),
      ),
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: _title,
                autofocus: true,
                enabled: !isSending,
                minLines: 1,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.singleLineFormatter,
                  LengthLimitingTextInputFormatter(AniXDraft.titleLimit),
                ],
                onChanged: (title) => _change(_draft.copyWith(title: title)),
                style: AppTheme.tabTitleStyle.copyWith(
                  fontSize: 20,
                  height: 1.3,
                ),
                decoration: _plain(l10n.aniXTitleHint, bottom: 2),
              ),
              TextField(
                controller: _text,
                enabled: !isSending,
                minLines: 3,
                maxLines: 9,
                textCapitalization: TextCapitalization.sentences,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(AniXDraft.textLimit),
                ],
                onChanged: (text) => _change(_draft.copyWith(text: text)),
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppTheme.textReading,
                ),
                decoration: _plain(l10n.aniXTextHint, bottom: 10),
              ),
            ],
          ),
        ),
      ),
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Text(
            l10n.errorText(error),
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      _foot(context, isSending: isSending),
    ];
  }

  InputDecoration _plain(String hint, {required double bottom}) =>
      InputDecoration(
        hintText: hint,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        contentPadding: EdgeInsets.fromLTRB(20, 6, 20, bottom),
      );

  Widget _foot(BuildContext context, {required bool isSending}) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: isSending ? null : _pickAudience,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 13),
                  side: const BorderSide(color: AppTheme.borderSubtle),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  foregroundColor: AppTheme.textPrimary,
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Icon(
                      _draft.isPrivate ? AppIcons.lock : AppIcons.public,
                      size: 17,
                    ),
                    Flexible(
                      child: Text(
                        _draft.isPrivate ? l10n.aniXOnlyAniX : l10n.aniXSeen,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      AppIcons.chevronDown,
                      size: 15,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: _draft.canSend && !isSending ? _send : null,
            child: isSending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(l10n.replySend),
          ),
        ],
      ),
    );
  }
}
