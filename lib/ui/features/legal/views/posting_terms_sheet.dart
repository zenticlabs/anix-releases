import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';

/// Asked once per account, before the first post or comment: the rules in
/// short, the full texts and a button to accept. Pops `true` when accepted.
class PostingTermsSheet extends StatelessWidget {
  const PostingTermsSheet({
    super.key,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    this.message,
    this.onOpenKept,
  });

  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;

  /// Other rules than those of posting on AniList.
  final String? message;

  /// Shows what AniX's own forum keeps.
  final VoidCallback? onOpenKept;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SheetDragHandle()),
            const SizedBox(height: 16),
            Text(
              l10n.postingRulesTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message ?? l10n.postingRulesMessage,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              children: [
                TextButton(
                  onPressed: onOpenTerms,
                  child: Text(l10n.termsOfUse),
                ),
                TextButton(
                  onPressed: onOpenPrivacy,
                  child: Text(l10n.privacyPolicy),
                ),
                if (onOpenKept != null)
                  TextButton(
                    onPressed: onOpenKept,
                    child: Text(l10n.aniXKeeps),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.acceptTerms),
            ),
          ],
        ),
      ),
    );
  }
}
