import 'dart:async';

import 'package:anix/domain/models/account_options.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_value_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Settings > Anime & manga: how AniList writes titles and people's names,
/// and adult content. All saved in the AniList account.
class AnimeMangaSettingsView extends StatefulWidget {
  const AnimeMangaSettingsView({super.key, required this.viewModel});

  final AccountOptionsViewModel viewModel;

  @override
  State<AnimeMangaSettingsView> createState() => _AnimeMangaSettingsViewState();
}

class _AnimeMangaSettingsViewState extends State<AnimeMangaSettingsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.viewModel.load(),
    );
  }

  Future<void> _save(AccountOptions Function(AccountOptions) change) async {
    try {
      await widget.viewModel.update(change);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _pick({
    required String title,
    required String value,
    required List<String> values,
    required String Function(String) label,
    required AccountOptions Function(AccountOptions, String) apply,
  }) async {
    final picked = await showChoiceSheet<String>(
      context,
      title: title,
      value: value,
      options: [for (final v in values) (value: v, label: label(v))],
    );
    if (picked == null || picked == value || !mounted) return;
    await _save((o) => apply(o, picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          l10n.animeMangaSettings,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final vm = widget.viewModel;
            final options = vm.options;
            if (options == null) {
              return vm.error == null
                  ? const SizedBox.shrink()
                  : ErrorEmptyState(
                      pose: SuriPose.forError(vm.error!),
                      title: l10n.preferencesLoadError,
                      message: l10n.errorText(vm.error!),
                      actionLabel: l10n.tryAgain,
                      onAction: () => vm.load(force: true),
                    );
            }
            // Stylised languages (set on AniList's site) read as their base.
            final titleLanguage =
                AccountOptions.titleLanguages.contains(options.titleLanguage)
                ? options.titleLanguage
                : options.baseTitleLanguage;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                SettingsSection(
                  title: l10n.titlesHeader,
                  dividerIndent: 16,
                  footer: vm.allowsAdult ? null : l10n.savedInAniListNote,
                  children: [
                    SettingsValueTile(
                      title: l10n.titleLanguage,
                      value: withoutExample(
                        titleLanguageLabel(l10n, options.titleLanguage),
                      ),
                      onTap: () => _pick(
                        title: l10n.titleLanguage,
                        value: titleLanguage,
                        values: AccountOptions.titleLanguages,
                        label: (v) => titleLanguageLabel(l10n, v),
                        apply: (o, v) => o.copyWith(titleLanguage: v),
                      ),
                    ),
                    SettingsValueTile(
                      title: l10n.staffNames,
                      value: withoutExample(
                        staffNameLanguageLabel(l10n, options.staffNameLanguage),
                      ),
                      onTap: () => _pick(
                        title: l10n.staffNames,
                        value: options.staffNameLanguage,
                        values: AccountOptions.staffNameLanguages,
                        label: (v) => staffNameLanguageLabel(l10n, v),
                        apply: (o, v) => o.copyWith(staffNameLanguage: v),
                      ),
                    ),
                  ],
                ),
                if (vm.allowsAdult) const SizedBox(height: 20),
                SettingsSection(
                  title: l10n.contentHeader,
                  dividerIndent: 16,
                  footer: l10n.savedInAniListNote,
                  children: [
                    if (vm.allowsAdult)
                      AppSwitchTile(
                        title: l10n.adultContent,
                        subtitle: l10n.adultContentSubtitle,
                        value: options.displayAdultContent,
                        onChanged: (v) {
                          unawaited(HapticFeedback.selectionClick());
                          _save((o) => o.copyWith(displayAdultContent: v));
                        },
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
