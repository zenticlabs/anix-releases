import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// What AniX's own forum is for, to who opens it for the first time.
class AniXGuideSheet extends StatelessWidget {
  const AniXGuideSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 6),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Suri stands on the block's edge.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 14, 8, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 6,
                              children: [
                                Text(
                                  l10n.aniXGuideTitle,
                                  style: const TextStyle(
                                    fontSize: 23,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  l10n.aniXGuideMessage,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    height: 1.4,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SuriIllustration(
                          pose: SuriPose.suggesting,
                          size: 124,
                        ),
                      ],
                    ),
                    SolidBlock(
                      radius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Column(
                        children: [
                          for (final (icon, title, message) in [
                            (
                              AppIcons.edit,
                              l10n.aniXGuideWrite,
                              l10n.aniXGuideWriteMessage,
                            ),
                            (
                              AppIcons.arrowUp,
                              l10n.aniXGuideVote,
                              l10n.aniXGuideVoteMessage,
                            ),
                            (
                              AppIcons.bell,
                              l10n.aniXGuideAnswer,
                              l10n.aniXGuideAnswerMessage,
                            ),
                          ])
                            _row(context, icon, title, message),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.welcomeGotIt, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String title,
    String message,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      spacing: 15,
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.4,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
