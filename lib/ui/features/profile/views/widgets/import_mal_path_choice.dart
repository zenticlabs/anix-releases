import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_favorite_row.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// First screen once a MAL profile is loaded: Suri's advice, how to import
/// the lists (AniList's site or the app) and the options that apply.
class ImportMalPathChoice extends StatefulWidget {
  const ImportMalPathChoice({super.key, required this.viewModel});

  final ImportMalViewModel viewModel;

  @override
  State<ImportMalPathChoice> createState() => _ImportMalPathChoiceState();
}

class _ImportMalPathChoiceState extends State<ImportMalPathChoice> {
  bool _favoritesOpen = false;

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final l10n = context.l10n;
    final preview = vm.profilePreview!;
    final hasList = vm.listCount > 0;
    final viaApp = vm.importPath == MalImportPath.app;
    final hasFavorites =
        preview.favorites.isNotEmpty || preview.favoritesError != null;

    final options = <Widget>[
      if (hasList && viaApp)
        _SwitchRow(
          title: l10n.overwriteExisting,
          value: vm.overwriteExisting,
          onChanged: vm.setOverwriteExisting,
        ),
      if (hasList)
        _SwitchRow(
          title: l10n.approximateDates,
          subtitle: l10n.approximateDatesHint,
          value: vm.useFallbackDates,
          onChanged: vm.setUseFallbackDates,
        ),
      if (hasFavorites) _favoritesRow(context, vm),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportMalSuriTip(
          pose: !hasList
              ? SuriPose.checklist
              : vm.listNeedsSite
              ? SuriPose.invite
              : SuriPose.checklist,
          message: !hasList
              ? l10n.suriAdviceNoList
              : vm.listNeedsSite
              ? l10n.suriAdviceBigList
              : l10n.suriAdviceSmallList,
        ),
        if (hasList) ...[
          const SizedBox(height: 18),
          ImportMalSectionLabel(l10n.importHowLabel),
          _PathOption(
            selected: vm.importPath == MalImportPath.site,
            title: l10n.importPathSiteTitle,
            badge: vm.listNeedsSite ? l10n.importPathRecommended : null,
            body: l10n.importPathSiteBody,
            onTap: () => vm.setImportPath(MalImportPath.site),
          ),
          const SizedBox(height: 10),
          _PathOption(
            selected: viaApp,
            title: l10n.importPathAppTitle,
            body: vm.listNeedsSite
                ? l10n.importPathAppLimit(
                    ImportMalViewModel.apiListImportLimit,
                    vm.listCount,
                  )
                : l10n.importPathAppBody,
            onTap: vm.listNeedsSite
                ? null
                : () => vm.setImportPath(MalImportPath.app),
          ),
        ],
        if (options.isNotEmpty) ...[
          const SizedBox(height: 14),
          // A Material, not a decorated box: the rows' ink must show.
          Material(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    options[i],
                  ],
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _favoritesRow(BuildContext context, ImportMalViewModel vm) {
    final l10n = context.l10n;
    final preview = vm.profilePreview!;
    final value = vm.matchedNewFavoritesCount == 0
        ? l10n.favoritesNoneNew
        : l10n.favoritesNewSelected(
            vm.selectedNewFavoritesCount,
            vm.matchedNewFavoritesCount,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: preview.favorites.isEmpty
              ? null
              : () => setState(() => _favoritesOpen = !_favoritesOpen),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.favorites, style: _rowTitle),
                      Text(
                        preview.favoritesError != null
                            ? l10n.errorText(preview.favoritesError!)
                            : l10n.favoritesImportedHere,
                        style: _rowSubtitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(value, style: _rowSubtitle),
                if (preview.favorites.isNotEmpty)
                  AnimatedRotation(
                    turns: _favoritesOpen ? 0.25 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(
                      AppIcons.chevronRight,
                      size: 18,
                      color: AppTheme.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: _favoritesOpen
              ? ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.only(bottom: 8),
                    itemCount: preview.favorites.length,
                    itemBuilder: (_, index) => ImportMalFavoriteRow(
                      item: preview.favorites[index],
                      onChanged: (checked) => vm.toggleFavorite(index, checked),
                    ),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

const TextStyle _rowTitle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w700,
  color: AppTheme.textPrimary,
);
const TextStyle _rowSubtitle = TextStyle(
  fontSize: 12,
  color: AppTheme.textSecondary,
);

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppSwitchTile(
      title: title,
      subtitle: subtitle,
      titleStyle: _rowTitle,
      padding: EdgeInsets.zero,
      value: value,
      onChanged: onChanged,
    );
  }
}

/// One way to import the lists, as a radio card. A null [onTap] shows it
/// unavailable, with [body] saying why.
class _PathOption extends StatelessWidget {
  const _PathOption({
    required this.selected,
    required this.title,
    required this.body,
    required this.onTap,
    this.badge,
  });

  final bool selected;
  final String title;
  final String body;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final enabled = onTap != null;
    final titleColor = enabled ? AppTheme.textPrimary : AppTheme.textMuted;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      enabled: enabled,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.08)
            : AppTheme.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: selected
              ? BorderSide(color: scheme.primary, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.only(top: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? scheme.primary : AppTheme.borderSubtle,
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: scheme.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: titleColor,
                            ),
                          ),
                          if (badge != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badge!,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.4,
                          color: enabled
                              ? AppTheme.textSecondary
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
