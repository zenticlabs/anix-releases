import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:flutter/material.dart';

/// Offers the newer version: what changed, then download and Android's
/// installer without leaving the app. Opened by `AppRoutes.appUpdate`.
class AppUpdateSheet extends StatelessWidget {
  const AppUpdateSheet({super.key, required this.viewModel});

  final AppUpdateViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final update = viewModel.available;
        if (update == null) return const SizedBox.shrink();
        final size = update.sizeBytes;
        final notes = update.notesFor(
          Localizations.localeOf(context).languageCode,
        );
        final progress = viewModel.progress;
        final error = viewModel.error;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SuriIllustration(pose: SuriPose.cheering, size: 96),
                const SizedBox(height: 12),
                Text(
                  l10n.updateAvailableTitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.sectionTitleStyle,
                ),
                const SizedBox(height: 4),
                Text(
                  size == null
                      ? l10n.updateVersion(update.versionName)
                      : l10n.updateVersionWithSize(
                          update.versionName,
                          (size / (1024 * 1024)).toStringAsFixed(0),
                        ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.sizeOf(context).height * 0.3,
                    ),
                    child: SingleChildScrollView(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          notes,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textPrimary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                if (progress != null) ...[
                  LinearProgressIndicator(
                    value: progress > 0 ? progress : null,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.updateDownloading((progress * 100).round()),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ] else ...[
                  if (error != null) ...[
                    Text(
                      l10n.errorText(error),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: scheme.error),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: () {
                            viewModel.postpone();
                            Navigator.of(context).pop();
                          },
                          child: Text(l10n.updateLater),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: viewModel.install,
                          child: Text(l10n.updateNow),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
