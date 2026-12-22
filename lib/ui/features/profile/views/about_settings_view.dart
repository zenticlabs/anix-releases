import 'package:anix/core/config/app_config.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/playful_suri.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/legal/views/legal_view.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// "About AniX": version, unofficial-client note and a link to AniList.
class AboutSettingsView extends StatelessWidget {
  const AboutSettingsView({super.key, this.appUpdateViewModel});

  /// Gives the installed version.
  final AppUpdateViewModel? appUpdateViewModel;

  /// Suri waving, as on the onboarding screen.
  static const suriAsset = 'assets/images/suri_wave.png';

  Future<void> _openAniList(BuildContext context) async {
    final uri = Uri.parse('https://anilist.co');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        showAppSnackBar(
          context,
          context.l10n.couldNotOpenBrowser,
          type: AppSnackBarType.error,
        );
      }
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          context.l10n.couldNotOpenBrowser,
          type: AppSnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          context.l10n.aboutApp(AppConfig.appName),
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          children: [
            SolidBlock(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(
                    child: PlayfulSuri(
                      initialAsset: AboutSettingsView.suriAsset,
                      size: 150,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppConfig.appFullTitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (appUpdateViewModel?.installed case final installed?) ...[
                    SizedBox(height: 4),
                    Text(
                      context.l10n.versionLabel(installed.versionName),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  SizedBox(height: 6),
                  Text(
                    context.l10n.unofficialClient,
                    style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SettingsSection(
              children: [
                SettingsTile(
                  icon: AppIcons.openExternal,
                  iconColor: scheme.primary,
                  title: context.l10n.openAniListInBrowser,
                  subtitle: 'anilist.co',
                  onTap: () => _openAniList(context),
                ),
                SettingsTile(
                  icon: AppIcons.privacy,
                  iconColor: scheme.primary,
                  title: context.l10n.privacyPolicy,
                  onTap: () => AppRoutes.legal(context, LegalDocument.privacy),
                ),
                SettingsTile(
                  icon: AppIcons.terms,
                  iconColor: scheme.primary,
                  title: context.l10n.termsOfUse,
                  onTap: () => AppRoutes.legal(context, LegalDocument.terms),
                ),
                SettingsTile(
                  icon: AppIcons.mail,
                  iconColor: scheme.primary,
                  title: context.l10n.contactDeveloper,
                  subtitle: 'github.com/${AppConfig.updateRepository}',
                  onTap: () => openExternalLink(context, AppConfig.contactUrl),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
