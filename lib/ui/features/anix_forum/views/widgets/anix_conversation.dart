import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_thread_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A private thread: its author and AniX in bubbles, the newest at the end,
/// over the field that goes on with it.
class AniXConversation extends StatefulWidget {
  const AniXConversation({
    super.key,
    required this.viewModel,
    required this.thread,
    required this.onOpenUrl,
    required this.onSend,
  });

  final AniXThreadViewModel viewModel;
  final AniXThread thread;
  final ValueChanged<String> onOpenUrl;

  /// Whether the text was sent.
  final Future<bool> Function(String text) onSend;

  @override
  State<AniXConversation> createState() => _AniXConversationState();
}

class _AniXConversationState extends State<AniXConversation> {
  late final _controller = TextEditingController(
    text: widget.viewModel.draftFor(null),
  );
  bool _isSending = false;

  /// The spoilers already shown, by message; 0 is the opening one.
  final Map<int, Set<int>> _revealed = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isSending) return;
    setState(() => _isSending = true);
    final sent = await widget.onSend(text);
    if (!mounted) return;
    if (sent) _controller.clear();
    setState(() => _isSending = false);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final messages = [
      if (vm.isWhole) (id: 0, blocks: widget.thread.blocks, isTeam: false),
      for (final post in vm.items)
        (id: post.id, blocks: post.blocks, isTeam: post.isTeam),
    ];
    final error = vm.error;
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: Align(
              alignment: Alignment.topCenter,
              // From its end, where the newest is; a short one starts on top.
              child: ListView(
                reverse: true,
                shrinkWrap: true,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: InlineErrorBanner(error: error, onRetry: vm.load),
                    )
                  else if (!vm.isWhole)
                    const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  for (var i = messages.length - 1; i >= 0; i--)
                    _message(
                      messages[i].id,
                      messages[i].blocks,
                      isTeam: messages[i].isTeam,
                      opensTurn:
                          i == 0 ||
                          messages[i - 1].isTeam != messages[i].isTeam,
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: 6, bottom: 6),
                    child: Text(
                      vm.isTeam
                          ? context.l10n.aniXPrivateWith(
                              widget.thread.author.name,
                            )
                          : context.l10n.aniXPrivateExplanation,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (!widget.thread.isLocked && vm.isWhole) _field(context),
      ],
    );
  }

  /// The other side's are on the left, under its name where it starts
  /// talking ([opensTurn]).
  Widget _message(
    int id,
    List<ReviewBlock> blocks, {
    required bool isTeam,
    required bool opensTurn,
  }) {
    final isOther = isTeam != widget.viewModel.isTeam;
    return Padding(
      key: ValueKey(id),
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: isOther
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        children: [
          if (isOther && opensTurn)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: isTeam
                  ? const _AniXName()
                  : AuthorLine(user: widget.thread.author, date: ''),
            ),
          LayoutBuilder(
            builder: (context, constraints) => ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.82,
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isOther
                      ? AppTheme.surfaceElevated
                      : Color.alphaBlend(
                          AppTheme.brandSky.withValues(alpha: 0.26),
                          AppTheme.amoledBlack,
                        ),
                  borderRadius: BorderRadius.circular(18).copyWith(
                    bottomLeft: isOther ? const Radius.circular(5) : null,
                    bottomRight: isOther ? null : const Radius.circular(5),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: IntrinsicWidth(
                    child: Column(
                      children: [
                        for (final (index, block) in blocks.indexed)
                          ReviewBlockView(
                            block: block,
                            isFirst: index == 0,
                            isLast: index == blocks.length - 1,
                            fontSize: 14.5,
                            revealed: _revealed[id] ?? const {},
                            onReveal: (spoiler) => setState(
                              () => (_revealed[id] ??= {}).add(spoiler),
                            ),
                            onOpenUrl: widget.onOpenUrl,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(BuildContext context) {
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppTheme.surfaceBase,
        border: Border(top: BorderSide(color: AppTheme.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  enabled: !_isSending,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(AniXDraft.textLimit),
                  ],
                  onChanged: (text) => widget.viewModel.keepDraft(null, text),
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: l10n.aniXMessage,
                    filled: true,
                    fillColor: AppTheme.surfaceCard,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                    border: _shape,
                    enabledBorder: _shape,
                    focusedBorder: _shape,
                    disabledBorder: _shape,
                  ),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _controller,
                builder: (context, value, _) => IconButton(
                  onPressed: value.text.trim().isEmpty || _isSending
                      ? null
                      : () => unawaited(_send()),
                  tooltip: l10n.replySend,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    foregroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  icon: const Icon(AppIcons.send),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static final OutlineInputBorder _shape = OutlineInputBorder(
    borderRadius: BorderRadius.circular(24),
    borderSide: BorderSide.none,
  );
}

class _AniXName extends StatelessWidget {
  const _AniXName();

  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AniXLogo(),
      SizedBox(width: 10),
      Text(
        'AniX',
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: AppTheme.textPrimary,
        ),
      ),
    ],
  );
}
