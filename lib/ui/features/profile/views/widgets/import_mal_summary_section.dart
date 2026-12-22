import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:flutter/material.dart';

/// What a finished, cancelled or interrupted MAL import did.
class ImportMalSummarySection extends StatelessWidget {
  const ImportMalSummarySection({super.key, required this.viewModel});

  final ImportMalViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final scheme = Theme.of(context).colorScheme;
    final s = vm.summary!;
    final title = s.cancelled
        ? context.l10n.importCancelled
        : s.error != null
        ? context.l10n.importInterrupted
        : context.l10n.importFinished;

    return SolidBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SuriIllustration(
                pose: s.cancelled || s.error != null
                    ? SuriPose.importInterrupted
                    : SuriPose.importFinished,
                size: 64,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          if (s.error != null) ...[
            const SizedBox(height: 8),
            Text(
              context.l10n.errorText(s.error!),
              style: TextStyle(fontSize: 12.5, color: scheme.error),
            ),
          ],
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              ImportMalStatBadge(
                label: context.l10n.lists,
                value: s.importedListEntries,
              ),
              ImportMalStatBadge(
                label: context.l10n.favorites,
                value: s.importedFavorites,
              ),
              ImportMalStatBadge(label: context.l10n.skipped, value: s.skipped),
              ImportMalStatBadge(
                label: context.l10n.noMatch,
                value: s.notFoundTitles.length,
              ),
              ImportMalStatBadge(
                label: context.l10n.failures,
                value: s.failedTitles.length,
              ),
            ],
          ),
          if (s.notFoundTitles.isNotEmpty || s.failedTitles.isNotEmpty) ...[
            const SizedBox(height: 8),
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 4),
                title: Text(
                  context.l10n.detailsCount(
                    s.notFoundTitles.length + s.failedTitles.length,
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                children: [
                  for (final name in s.notFoundTitles.take(30))
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.l10n.importNoMatchItem(name),
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  for (final name in s.failedTitles.take(30))
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        context.l10n.importFailedItem(name),
                        style: TextStyle(fontSize: 11.5, color: scheme.error),
                      ),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: vm.clearSummary,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(context.l10n.newImport, maxLines: 1),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).pop(vm.didImportAnything),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(context.l10n.done, maxLines: 1),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
