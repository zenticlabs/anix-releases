import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/app_update/views/widgets/update_notes.dart';
import 'package:flutter/material.dart';

/// Offers the newer version: what changed, then download and Android's
/// installer without leaving the app. Opened by `AppRoutes.appUpdate`.
class AppUpdateSheet extends StatelessWidget {
  const AppUpdateSheet({super.key, required this.viewModel});

  final AppUpdateViewModel viewModel;

  static const _buttonHeight = 52.0;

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
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const SheetDragHandle(),
              const SizedBox(height: 6),
              // Suri stands on the block's edge.
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.updateAvailableTitle,
                              style: const TextStyle(
                                fontSize: 23,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              size == null
                                  ? l10n.updateVersion(update.versionName)
                                  : l10n.updateVersionWithSize(
                                      update.versionName,
                                      (size / (1024 * 1024)).toStringAsFixed(0),
                                    ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SuriIllustration(pose: SuriPose.cheering, size: 124),
                  ],
                ),
              ),
              if (notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SolidBlock(
                    radius: 20,
                    padding: EdgeInsets.zero,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.sizeOf(context).height * 0.38,
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: UpdateNotes(notes: notes),
                      ),
                    ),
                  ),
                ),
              if (error != null && progress == null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Text(
                    l10n.errorText(error),
                    style: TextStyle(fontSize: 13, color: scheme.error),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: progress != null
                    ? _progress(context, progress)
                    : _buttons(context),
              ),
            ],
          ),
        );
      },
    );
  }

  /// In the buttons' place and as tall, so that nothing moves.
  Widget _progress(BuildContext context, double progress) {
    final primary = Theme.of(context).colorScheme.primary;
    return ClipRRect(
      borderRadius: BorderRadius.circular(_buttonHeight / 2),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: LinearProgressIndicator(
              value: progress > 0 ? progress : null,
              color: primary.withValues(alpha: 0.35),
              backgroundColor: AppTheme.surfaceCard,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _buttonHeight),
            child: Center(
              heightFactor: 1,
              child: Text(
                context.l10n.updateDownloading((progress * 100).round()),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buttons(BuildContext context) {
    final l10n = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    const label = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 15.5,
      fontWeight: FontWeight.w800,
    );
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(_buttonHeight),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: const StadiumBorder(),
              backgroundColor: AppTheme.surfaceCard,
              foregroundColor: AppTheme.textPrimary,
              textStyle: label,
            ),
            onPressed: () {
              viewModel.postpone();
              Navigator.of(context).pop();
            },
            child: Text(l10n.updateLater),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(_buttonHeight),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: const StadiumBorder(),
              foregroundColor: DynamicColorUtils.contrastText(primary),
              textStyle: label,
            ),
            onPressed: viewModel.install,
            icon: const Icon(AppIcons.download, size: 20),
            label: Text(l10n.updateNow),
          ),
        ),
      ],
    );
  }
}
