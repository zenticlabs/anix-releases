import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:flutter/material.dart';

/// Live counters and progress bar while a MAL import runs.
class ImportMalProgressSection extends StatelessWidget {
  const ImportMalProgressSection({super.key, required this.viewModel});

  final ImportMalViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final scheme = Theme.of(context).colorScheme;
    final p = vm.progress!;
    return SolidBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SuriIllustration(pose: SuriPose.importingList, size: 64),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.malImportStep(p.phase),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: p.total > 0 ? p.fraction : null,
              minHeight: 7,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              ImportMalStatBadge(
                label: context.l10n.imported,
                value: p.imported,
              ),
              ImportMalStatBadge(label: context.l10n.skipped, value: p.skipped),
              ImportMalStatBadge(
                label: context.l10n.noMatch,
                value: p.notFound,
              ),
              ImportMalStatBadge(label: context.l10n.failures, value: p.failed),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: vm.cancelImport,
            style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }
}
