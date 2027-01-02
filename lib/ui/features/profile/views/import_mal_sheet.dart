import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_path_choice.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_profile_header.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_profile_search.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_progress_section.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_shared.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_site_step.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_summary_section.dart';
import 'package:anix/ui/features/profile/views/widgets/import_mal_xml_tab.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class ImportMalSheet extends StatefulWidget {
  const ImportMalSheet({
    super.key,
    required this.viewModel,
    this.pickXmlOverride,
    this.saveXmlOverride,
    this.openUrlOverride,
  });

  /// Owned by `AppRoutes.malImport`, not disposed here.
  final ImportMalViewModel viewModel;
  final Future<({String name, Uint8List bytes})?> Function()? pickXmlOverride;

  /// Test seams for saving the site-import XML (returns whether it was
  /// saved) and opening AniList's importer (returns whether it opened).
  final Future<bool> Function(String fileName, Uint8List bytes)?
  saveXmlOverride;
  final Future<bool> Function(Uri uri)? openUrlOverride;

  @override
  State<ImportMalSheet> createState() => _ImportMalSheetState();
}

class _ImportMalSheetState extends State<ImportMalSheet> {
  ImportMalViewModel get _viewModel => widget.viewModel;
  final TextEditingController _usernameController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _searchProfile() async {
    FocusScope.of(context).unfocus();
    await _viewModel.loadMalProfile(_usernameController.text);
  }

  Future<void> _pickXmlFile() async {
    if (widget.pickXmlOverride != null) {
      final picked = await widget.pickXmlOverride!();
      if (picked == null || !mounted) return;
      await _viewModel.loadXmlBytes(picked.bytes, picked.name);
      return;
    }
    final files = await FilePicker.pickFiles();
    if (files.isEmpty || !mounted) return;
    final picked = files.first;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    await _viewModel.loadXmlBytes(bytes, picked.name);
  }

  Future<void> _saveSiteXml(MediaType type) async {
    bool saved;
    try {
      final file = await _viewModel.siteExportFile(type);
      if (file == null || !mounted) return;
      final override = widget.saveXmlOverride;
      saved = override != null
          ? await override(file.fileName, file.bytes)
          : await FilePicker.saveFile(
                  fileName: file.fileName,
                  bytes: file.bytes,
                  mimeType: 'text/xml',
                ) !=
                null;
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.malXmlSaveFailed,
        type: AppSnackBarType.error,
      );
      return;
    }
    if (!saved || !mounted) return;
    _viewModel.markXmlSaved(type);
    showAppSnackBar(
      context,
      context.l10n.malXmlSaved,
      type: AppSnackBarType.success,
    );
  }

  Future<void> _openAniListImporter() async {
    final uri = Uri.parse(AppConfig.aniListImportUrl);
    var opened = false;
    try {
      final override = widget.openUrlOverride;
      opened = override != null
          ? await override(uri)
          : await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (opened || !mounted) return;
    showAppSnackBar(
      context,
      context.l10n.couldNotOpenBrowser,
      type: AppSnackBarType.error,
    );
  }

  void _close() => Navigator.of(context).pop(_viewModel.didImportAnything);

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final vm = _viewModel;
        final preview = vm.selectedTab == 0 && !vm.isLoadingSource
            ? vm.profilePreview
            : null;
        final bottomBar = _bottomBar(vm, preview != null);

        return PopScope(
          // Going back or tapping outside tells of an import too.
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !vm.isImporting) _close();
          },
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 10),
                    const SheetDragHandle(),
                    if (preview != null)
                      ImportMalProfileHeader(
                        preview: preview,
                        onChangeProfile: vm.isImporting
                            ? null
                            : vm.clearProfile,
                        onClose: vm.isImporting ? null : _close,
                      )
                    else
                      _titleRow(vm),
                    const Divider(height: 1),
                    Flexible(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (preview == null && vm.readsProfiles) ...[
                              _tabs(vm),
                              const SizedBox(height: 20),
                            ],
                            if (vm.error != null) ...[
                              ImportMalErrorBanner(
                                message: context.l10n.errorText(vm.error!),
                              ),
                              const SizedBox(height: 12),
                            ],
                            _body(vm, preview != null),
                          ],
                        ),
                      ),
                    ),
                    if (bottomBar != null) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                        child: bottomBar,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _titleRow(ImportMalViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.importFromMal,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          if (!vm.isImporting)
            IconButton(
              onPressed: _close,
              icon: const Icon(AppIcons.close, color: AppTheme.textMuted),
              tooltip: context.l10n.close,
            ),
        ],
      ),
    );
  }

  Widget _tabs(ImportMalViewModel vm) {
    return SegmentedButton<int>(
      segments: [
        ButtonSegment<int>(
          value: 0,
          icon: const Icon(AppIcons.findPeople, size: 16),
          label: Text(context.l10n.malProfile),
        ),
        ButtonSegment<int>(
          value: 1,
          icon: const Icon(AppIcons.uploadFile, size: 16),
          label: Text(context.l10n.xmlFile),
        ),
      ],
      selected: {vm.selectedTab},
      showSelectedIcon: false,
      onSelectionChanged: vm.isImporting
          ? null
          : (selection) {
              HapticFeedback.selectionClick();
              vm.setTab(selection.first);
            },
    );
  }

  Widget _body(ImportMalViewModel vm, bool profileLoaded) {
    if (vm.isImporting && vm.progress != null) {
      return ImportMalProgressSection(viewModel: vm);
    }
    if (vm.summary != null) return ImportMalSummarySection(viewModel: vm);
    if (vm.selectedTab == 1) {
      return ImportMalXmlTab(
        viewModel: vm,
        onPickFile: _pickXmlFile,
        onOpenImporter: _openAniListImporter,
      );
    }
    if (!profileLoaded) {
      return ImportMalProfileSearch(
        viewModel: vm,
        usernameController: _usernameController,
        onSearch: _searchProfile,
      );
    }
    if (vm.isOnSiteStep) {
      return ImportMalSiteStep(
        viewModel: vm,
        onSaveXml: _saveSiteXml,
        onOpenImporter: _openAniListImporter,
      );
    }
    return ImportMalPathChoice(viewModel: vm);
  }

  /// The pinned action of the loaded profile's screens; null elsewhere
  /// (search, XML tab, progress and summary carry their own buttons).
  Widget? _bottomBar(ImportMalViewModel vm, bool profileLoaded) {
    if (!profileLoaded || vm.isImporting || vm.summary != null) return null;
    final l10n = context.l10n;
    if (vm.isOnSiteStep) {
      return Row(
        children: [
          OutlinedButton(
            onPressed: vm.leaveSiteStep,
            style: _barButtonStyle(outlined: true),
            child: Text(l10n.back),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton(
              onPressed: _close,
              style: _barButtonStyle(),
              child: Text(l10n.done),
            ),
          ),
        ],
      );
    }
    if (vm.listCount > 0 && vm.importPath == MalImportPath.site) {
      return FilledButton(
        onPressed: vm.continueToSite,
        style: _barButtonStyle(),
        child: Text(l10n.continueOnSite),
      );
    }
    final count = vm.pendingImportCount;
    return FilledButton(
      onPressed: count == 0 ? null : vm.startImport,
      style: _barButtonStyle(),
      child: Text(
        vm.listCount == 0
            ? l10n.importFavoritesButton(count)
            : l10n.importCountTo(count, vm.anilistUsername),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  ButtonStyle _barButtonStyle({bool outlined = false}) {
    const padding = EdgeInsets.symmetric(vertical: 14, horizontal: 20);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    final text = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontWeight: FontWeight.w700,
    );
    return outlined
        ? OutlinedButton.styleFrom(
            padding: padding,
            shape: shape,
            textStyle: text,
          )
        : FilledButton.styleFrom(
            padding: padding,
            shape: shape,
            textStyle: text,
          );
  }
}
