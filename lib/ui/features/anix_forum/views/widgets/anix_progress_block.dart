import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_answer_card.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_block.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_steps.dart';
import 'package:flutter/material.dart';

/// How a public thread goes: AniX's answer, or what it waits for.
class AniXProgressBlock extends StatelessWidget {
  const AniXProgressBlock({
    super.key,
    required this.thread,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
  });

  final AniXThread thread;

  /// The spoilers already shown, by post.
  final Map<int, Set<int>> revealed;
  final void Function(int post, int spoiler) onReveal;
  final ValueChanged<String> onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answer = thread.answer;
    final Widget block;
    if (thread.publication == AniXPublication.waiting) {
      block = AniXNoticeBlock(
        title: l10n.aniXWaiting,
        message: thread.isMine ? l10n.aniXWaitingExplanation : '',
      );
    } else if (thread.publication == AniXPublication.refused) {
      block = AniXNoticeBlock(
        title: l10n.aniXRefusedTitle,
        message: thread.refusalText(l10n),
      );
    } else if (answer != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: AniXAnswerCard(
          thread: thread,
          answer: answer,
          revealed: revealed[answer.id] ?? const {},
          onReveal: (spoiler) => onReveal(answer.id, spoiler),
          onOpenUrl: onOpenUrl,
        ),
      );
    } else {
      final isNew = thread.progress == AniXProgress.received;
      block = AniXNoticeBlock(
        title: isNew ? l10n.aniXReceivedTitle : thread.stateLabel(l10n),
        message: isNew ? l10n.aniXReceivedMessage : '',
        child: thread.type.steps.contains(thread.progress)
            ? AniXSteps(thread: thread)
            : null,
      );
    }
    return Padding(padding: const EdgeInsets.only(top: 18), child: block);
  }
}
