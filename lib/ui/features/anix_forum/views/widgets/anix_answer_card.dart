import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_logo.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_steps.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// AniX's main answer: a blue card unlike any other reply, with Suri standing
/// on it and, for what goes step by step, how far it is.
class AniXAnswerCard extends StatelessWidget {
  const AniXAnswerCard({
    super.key,
    required this.thread,
    required this.answer,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
  });

  final AniXThread thread;
  final AniXPost answer;

  /// The spoilers of the answer already shown.
  final Set<int> revealed;
  final ValueChanged<int> onReveal;
  final ValueChanged<String> onOpenUrl;

  static const double _suri = 92;

  SuriPose get _pose => switch (thread.progress) {
    AniXProgress.received || AniXProgress.declined => SuriPose.notebook,
    AniXProgress.planned => SuriPose.saved,
    AniXProgress.started => SuriPose.importingList,
    AniXProgress.done => SuriPose.cheering,
    AniXProgress.answered => SuriPose.suggesting,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = forumDate(l10n, answer.createdAt);
    final hasSteps = thread.type.steps.contains(thread.progress);
    return Stack(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: _suri - 1),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: AppTheme.brandSky,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AniXLogo(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aniXAnswered,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.brandInk,
                          ),
                        ),
                        Text(
                          [
                            if (thread.progress == AniXProgress.declined)
                              thread.stateLabel(l10n),
                            if (date.isNotEmpty) date,
                          ].join(', '),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.brandInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final (index, block) in answer.blocks.indexed)
                ReviewBlockView(
                  block: block,
                  isFirst: index == 0,
                  isLast: index == answer.blocks.length - 1,
                  fontSize: 15,
                  color: AppTheme.brandInk,
                  revealed: revealed,
                  onReveal: onReveal,
                  onOpenUrl: onOpenUrl,
                ),
              if (hasSteps) ...[
                const SizedBox(height: 12),
                AniXSteps(thread: thread, onSky: true),
              ],
            ],
          ),
        ),
        // Her feet on the card's edge.
        Positioned(
          top: 0,
          right: 8,
          child: SuriIllustration(pose: _pose, size: _suri),
        ),
      ],
    );
  }
}
