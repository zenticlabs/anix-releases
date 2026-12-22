import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:flutter/material.dart';

/// The "XML file" tab of the MAL import sheet: pick a MAL export, then
/// import it here when small or upload it on AniList's importer when big.
class ImportMalXmlTab extends StatelessWidget {
  const ImportMalXmlTab({
    super.key,
    required this.viewModel,
    required this.onPickFile,
    required this.onOpenImporter,
  });

  final ImportMalViewModel viewModel;
  final VoidCallback onPickFile;
  final VoidCallback onOpenImporter;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final l10n = context.l10n;
    final xml = vm.xmlPreview;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: onPickFile,
          icon: const Icon(AppIcons.folder, size: 18),
          label: Text(
            vm.xmlFileName ?? l10n.selectXmlFile,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (xml == null && !vm.readsProfiles) ...[
          const SizedBox(height: 12),
          Text(
            l10n.malExportHint,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.4,
              color: AppTheme.textMuted,
            ),
          ),
        ],
        if (xml != null) ...[
          const SizedBox(height: 20),
          ImportMalSuriTip(
            pose: vm.listNeedsSite ? SuriPose.invite : SuriPose.checklist,
            message: vm.listNeedsSite
                ? l10n.suriAdviceXmlSite(xml.totalCount)
                : l10n.suriAdviceApi(xml.totalCount),
          ),
          const SizedBox(height: 22),
          ImportMalSectionLabel(
            l10n.importSectionList,
            trailing: xml.sourceUsername == null
                ? null
                : l10n.importMalUser(xml.sourceUsername!),
          ),
          Text(
            '${l10n.importAnimeLabel(xml.animeEntries.length)}  ·  '
            '${l10n.importMangaLabel(xml.mangaEntries.length)}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
          const SizedBox(height: 12),
          if (vm.listNeedsSite)
            FilledButton.icon(
              onPressed: onOpenImporter,
              icon: const Icon(AppIcons.openExternal, size: 18),
              label: Text(l10n.malSiteOpenImporter),
            )
          else ...[
            AppSwitchTile(
              title: l10n.overwriteExisting,
              titleStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
              padding: EdgeInsets.zero,
              value: vm.overwriteExisting,
              onChanged: vm.setOverwriteExisting,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: xml.totalCount == 0 ? null : vm.startImport,
              icon: const Icon(AppIcons.sync, size: 18),
              label: Text(
                l10n.importCountTo(xml.totalCount, vm.anilistUsername),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ],
      ],
    );
  }
}
