import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/appearance_selectors.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppearanceSetupView extends StatelessWidget {
  const AppearanceSetupView({super.key, required this.authViewModel});

  final AuthViewModel authViewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: authViewModel,
      builder: (context, _) {
        final session = authViewModel.session;
        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: SuriIllustration(
                          pose: SuriPose.appearance,
                          size: 104,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.l10n.appearanceSetupTitle(AppConfig.appName),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.l10n.appearanceSetupMessage,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          context.l10n.colorThemeHeader,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                      AccentPresetSelectorGrid(
                        selectedPreset: session.accentPreset,
                        onSelectPreset: authViewModel.setAccentPreset,
                      ),
                      const SizedBox(height: 22),
                      Padding(
                        padding: EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          context.l10n.scoreStyleHeader,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                      ScoreStyleSelectorGrid(
                        selectedStyle: session.scoreStyle,
                        accentColor: session.accentPreset.primary,
                        onSelectStyle: authViewModel.setScoreStyle,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: AppTheme.amoledBlack,
                    border: Border(
                      top: BorderSide(color: AppTheme.borderSubtle),
                    ),
                  ),
                  child: FilledButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      authViewModel.completeAppearanceSetup();
                    },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      context.l10n.continueAction,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
