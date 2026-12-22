import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:flutter/material.dart';

/// Second screen of the site path: save each XML file (with its saved
/// state), then open AniList's importer and upload them.
class ImportMalSiteStep extends StatelessWidget {
  const ImportMalSiteStep({
    super.key,
    required this.viewModel,
    required this.onSaveXml,
    required this.onOpenImporter,
  });

  final ImportMalViewModel viewModel;
  final ValueChanged<MediaType> onSaveXml;
  final VoidCallback onOpenImporter;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final l10n = context.l10n;
    final favorites = vm.siteFavoritesImported;
    final animeCount = vm.siteExportCount(MediaType.anime);
    final mangaCount = vm.siteExportCount(MediaType.manga);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportMalSuriTip(
          pose: SuriPose.importingList,
          message: favorites > 0
              ? l10n.suriSiteFavoritesDone(favorites)
              : l10n.suriSiteReady,
        ),
        const SizedBox(height: 18),
        ImportMalSectionLabel(l10n.siteStepSaveFiles),
        if (animeCount > 0)
          _FileRow(
            title: l10n.siteFileAnime,
            subtitle: l10n.siteFileEntries(animeCount),
            saved: vm.isXmlSaved(MediaType.anime),
            onSave: () => onSaveXml(MediaType.anime),
          ),
        if (animeCount > 0 && mangaCount > 0) const SizedBox(height: 8),
        if (mangaCount > 0)
          _FileRow(
            title: l10n.siteFileManga,
            subtitle: l10n.siteFileEntries(mangaCount),
            saved: vm.isXmlSaved(MediaType.manga),
            onSave: () => onSaveXml(MediaType.manga),
          ),
        const SizedBox(height: 18),
        ImportMalSectionLabel(l10n.siteStepUpload),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            l10n.siteStepUploadHint,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        FilledButton.tonalIcon(
          onPressed: onOpenImporter,
          icon: const Icon(AppIcons.openExternal, size: 18),
          label: Text(l10n.malSiteOpenImporter),
        ),
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.title,
    required this.subtitle,
    required this.saved,
    required this.onSave,
  });

  final String title;
  final String subtitle;
  final bool saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppTheme.surfaceCard,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 60),
        padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
        child: Row(
          children: [
            const Icon(
              AppIcons.xmlFile,
              size: 22,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Saving again stays possible (e.g. the file was lost).
            TextButton.icon(
              onPressed: onSave,
              icon: Icon(
                saved ? AppIcons.checkCircle : AppIcons.download,
                size: 18,
              ),
              label: Text(saved ? l10n.xmlSaved : l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
