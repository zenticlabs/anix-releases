import 'dart:async';

import 'package:anix/domain/models/account_options.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/scoring_categories_sheet.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_value_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Settings > Lists: list preferences in groups, each row with its value.
/// Scores are an AniList account setting; the order is kept on the device.
class ListsSettingsView extends StatefulWidget {
  const ListsSettingsView({
    super.key,
    required this.viewModel,
    required this.accountOptionsViewModel,
  });

  final MyListViewModel viewModel;
  final AccountOptionsViewModel accountOptionsViewModel;

  @override
  State<ListsSettingsView> createState() => _ListsSettingsViewState();
}

class _ListsSettingsViewState extends State<ListsSettingsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.accountOptionsViewModel.load(),
    );
  }

  Future<void> _save(AccountOptions Function(AccountOptions) change) async {
    try {
      await widget.accountOptionsViewModel.update(change);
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

  /// Advanced scoring is set for the anime and the manga list together.
  void _setScoring(AdvancedScoring Function(AdvancedScoring) change) {
    unawaited(
      _save(
        (o) => o.copyWith(
          animeScoring: change(o.animeScoring),
          mangaScoring: change(o.animeScoring),
        ),
      ),
    );
  }

  Future<void> _editCategories(AccountOptions options) async {
    final names = await showScoringCategoriesSheet(
      context,
      categories: options.animeScoring.categories,
    );
    if (names == null || names.isEmpty || !mounted) return;
    _setScoring((s) => s.copyWith(categories: names));
  }

  Future<void> _pickScoreFormat(AccountOptions options) async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet<String>(
      context,
      title: l10n.scoringSystem,
      value: options.scoreFormat,
      options: [
        for (final format in AccountOptions.scoreFormats)
          (value: format, label: scoreFormatLabel(l10n, format)),
      ],
    );
    if (picked == null || !mounted) return;
    await _save((o) => o.copyWith(scoreFormat: picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          l10n.listsSettings,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            widget.viewModel,
            widget.accountOptionsViewModel,
          ]),
          builder: (context, _) {
            final account = widget.accountOptionsViewModel;
            final options = account.options;
            final scoring = options?.animeScoring;
            final scoringAvailable =
                options != null &&
                AdvancedScoring.supports(options.scoreFormat);
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                SettingsSection(
                  title: l10n.scoresHeader,
                  dividerIndent: 16,
                  footer: l10n.savedInAniListNote,
                  children: [
                    SettingsValueTile(
                      title: l10n.scoringSystem,
                      value: options == null
                          ? ''
                          : withoutExample(
                              scoreFormatLabel(l10n, options.scoreFormat),
                            ),
                      onTap: options == null
                          ? () => account.load(force: true)
                          : () => _pickScoreFormat(options),
                    ),
                    if (scoring != null) ...[
                      AppSwitchTile(
                        title: l10n.advancedScoring,
                        subtitle: scoringAvailable
                            ? l10n.advancedScoringSubtitle
                            : l10n.advancedScoringUnsupported,
                        value: scoringAvailable && scoring.enabled,
                        onChanged: scoringAvailable
                            ? (v) {
                                unawaited(HapticFeedback.selectionClick());
                                _setScoring((s) => s.copyWith(enabled: v));
                              }
                            : null,
                      ),
                      if (scoringAvailable && scoring.enabled)
                        SettingsValueTile(
                          title: l10n.scoringCategories,
                          value: l10n.categoriesCount(
                            scoring.categories.length,
                          ),
                          onTap: () => _editCategories(options),
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),
                SettingsSection(
                  title: l10n.orderHeader,
                  dividerIndent: 16,
                  footer: l10n.savedOnDeviceNote,
                  children: [
                    SettingsValueTile(
                      title: l10n.defaultOrder,
                      value: widget.viewModel.hasCustomDefaultSorts
                          ? l10n.defaultOrderCustomValue
                          : l10n.defaultOrderAppValue,
                      onTap: () => AppRoutes.defaultOrderSettings(context),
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
