import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/appearance_selectors.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:flutter/material.dart';

/// Settings > Appearance: accent theme, score style and cover colours.
class AppearanceSettingsView extends StatelessWidget {
  const AppearanceSettingsView({super.key, required this.authViewModel});

  final AuthViewModel authViewModel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          context.l10n.appearance,
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: authViewModel,
        builder: (context, _) {
          final session = authViewModel.session;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                SettingsSection(
                  title: context.l10n.colorThemeHeader,
                  plain: true,
                  children: [
                    AccentPresetSelectorGrid(
                      selectedPreset: session.accentPreset,
                      onSelectPreset: authViewModel.setAccentPreset,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SettingsSection(
                  title: context.l10n.scoreStyleHeader,
                  plain: true,
                  children: [
                    ScoreStyleSelectorGrid(
                      selectedStyle: session.scoreStyle,
                      accentColor: session.accentPreset.primary,
                      onSelectStyle: authViewModel.setScoreStyle,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SettingsSection(
                  title: context.l10n.detailsSectionHeader,
                  children: [
                    AppSwitchTile(
                      title: context.l10n.dynamicCoverColor,
                      subtitle: context.l10n.dynamicCoverColorSubtitle,
                      value: session.useDynamicCoverTheme,
                      onChanged: authViewModel.setUseDynamicCoverTheme,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
