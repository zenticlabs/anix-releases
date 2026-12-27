import 'dart:async';

import 'package:anix/domain/utils/post_markup.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What the sheet that answers a post needs from its forum.
class ForumReply {
  const ForumReply({
    required this.quotedName,
    required this.quotedText,
    required this.draft,
    required this.keepDraft,
    required this.preview,
    required this.ensureTermsAccepted,
    required this.send,
    this.note = '',
    this.maxLength,
  });

  /// What is being answered, and by whom.
  final String quotedName;
  final String quotedText;

  /// What was written and not sent; it stays for the next time.
  final String draft;
  final ValueChanged<String> keepDraft;

  /// The text as the forum will show it.
  final Future<List<ReviewBlock>> Function(String text) preview;
  final Future<bool> Function(BuildContext context) ensureTermsAccepted;
  final Future<void> Function(String text) send;

  /// Under the text, such as when others will see it.
  final String note;
  final int? maxLength;
}

/// Writes a [reply]; whether it was posted.
Future<bool> showForumReplySheet(BuildContext context, ForumReply reply) async {
  final posted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ForumReplySheet(reply: reply),
  );
  return posted ?? false;
}

class _ForumReplySheet extends StatefulWidget {
  const _ForumReplySheet({required this.reply});

  final ForumReply reply;

  @override
  State<_ForumReplySheet> createState() => _ForumReplySheetState();
}

class _ForumReplySheetState extends State<_ForumReplySheet> {
  late final _controller = TextEditingController(text: widget.reply.draft)
    ..addListener(_keep);
  final _focus = FocusNode();

  Object? _error;

  /// The text as AniList will show it, instead of the field.
  List<ReviewBlock>? _preview;
  final Set<int> _revealed = {};
  bool _isPreviewing = false;
  bool _isSending = false;

  void _keep() => widget.reply.keepDraft(_controller.text);

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;
    if (!await widget.reply.ensureTermsAccepted(context) || !mounted) return;
    unawaited(HapticFeedback.lightImpact());
    setState(() {
      _error = null;
      _isSending = true;
    });
    try {
      await widget.reply.send(text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _isSending = false);
  }

  Future<void> _togglePreview() async {
    if (_preview != null) {
      setState(() => _preview = null);
      _focus.requestFocus();
      return;
    }
    setState(() {
      _isPreviewing = true;
      _error = null;
    });
    try {
      final preview = await widget.reply.preview(_controller.text);
      if (!mounted) return;
      _revealed.clear();
      setState(() => _preview = preview);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
    if (mounted) setState(() => _isPreviewing = false);
  }

  void _mark(PostMark mark) {
    final value = _controller.value;
    final selection = value.selection;
    final end = value.text.length;
    final marked = addPostMark((
      text: value.text,
      start: selection.isValid ? selection.start : end,
      end: selection.isValid ? selection.end : end,
    ), mark);
    _controller.value = TextEditingValue(
      text: marked.text,
      selection: TextSelection(
        baseOffset: marked.start,
        extentOffset: marked.end,
      ),
    );
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const SheetDragHandle(),
              _header(context),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _quoted(),
                      if (_preview case final preview?)
                        _previewed(preview)
                      else
                        _field(context),
                    ],
                  ),
                ),
              ),
              if (widget.reply.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: Text(
                    widget.reply.note,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                  child: Text(
                    context.l10n.errorText(error),
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              _foot(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final canPreview = _controller.text.trim().isNotEmpty && !_isPreviewing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 10, 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.reply,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.sectionTitleStyle,
            ),
          ),
          TextButton(
            onPressed: canPreview ? _togglePreview : null,
            child: Text(
              _preview == null ? l10n.replyPreview : l10n.replyKeepWriting,
            ),
          ),
        ],
      ),
    );
  }

  /// What is being answered: the comment, or the opening post.
  Widget _quoted() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.reply.quotedName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.reply.quotedText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.4,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(BuildContext context) => TextField(
    controller: _controller,
    focusNode: _focus,
    autofocus: true,
    enabled: !_isSending,
    inputFormatters: [
      if (widget.reply.maxLength case final length?)
        LengthLimitingTextInputFormatter(length),
    ],
    minLines: 3,
    maxLines: 9,
    textCapitalization: TextCapitalization.sentences,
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

  Widget _previewed(List<ReviewBlock> blocks) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in blocks.indexed)
          ReviewBlockView(
            block: block,
            isFirst: index == 0,
            isLast: index == blocks.length - 1,
            fontSize: 14.5,
            revealed: _revealed,
            onReveal: (spoiler) => setState(() => _revealed.add(spoiler)),
            onOpenUrl: (url) => unawaited(LinkRoutes.open(context, url)),
          ),
      ],
    ),
  );

  Widget _foot(BuildContext context) {
    final l10n = context.l10n;
    final canSend = _controller.text.trim().isNotEmpty && !_isSending;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 16, 10),
      child: Row(
        children: [
          if (_preview == null)
            for (final (mark, icon, label) in [
              (PostMark.bold, AppIcons.bold, l10n.markBold),
              (PostMark.italic, AppIcons.italic, l10n.markItalic),
              (PostMark.link, AppIcons.link, l10n.markLink),
              (PostMark.spoiler, AppIcons.spoiler, l10n.markSpoiler),
            ])
              IconButton(
                onPressed: _isSending ? null : () => _mark(mark),
                tooltip: label,
                style: IconButton.styleFrom(
                  minimumSize: const Size.square(44),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(icon, size: 20, color: AppTheme.textSecondary),
              ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: canSend ? _send : null,
                child: _isSending
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        l10n.replySend,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
