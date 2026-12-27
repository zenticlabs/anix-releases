import 'package:anix/core/config/app_config.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/language_sheet.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_tile.dart';
import 'package:flutter/material.dart';

/// Settings: what applies on this device, then what is saved in the
/// AniList account, data and about. Each row says in a few words what is
/// inside (like AniList apps do).
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.authViewModel,
    this.onOpenMalImport,
    this.onOpenAniXForum,
    this.notificationsViewModel,
    this.appUpdateViewModel,
  });

  final AuthViewModel authViewModel;
  final AppUpdateViewModel? appUpdateViewModel;
  final VoidCallback? onOpenMalImport;
  final VoidCallback? onOpenAniXForum;
  final NotificationsViewModel? notificationsViewModel;

  Future<void> _openLanguage(BuildContext context) async {
    final choice = await showLanguageSheet(
      context,
      current: authViewModel.session.language,
    );
    if (choice != null) await authViewModel.setLanguage(choice);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          l10n.settings,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([authViewModel, appUpdateViewModel]),
        builder: (context, _) {
          final vm = authViewModel;
          final session = vm.session;
          final signedIn = session.isAuthenticated;
          final update = appUpdateViewModel?.available;
          final installed = appUpdateViewModel?.installed;
          final notifications = notificationsViewModel;
          final primary = Theme.of(context).colorScheme.primary;
          final error = Theme.of(context).colorScheme.error;

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                if (!signedIn) ...[
                  _GuestLoginCard(authViewModel: vm),
                  const SizedBox(height: 20),
                ],
                SettingsSection(
                  title: l10n.onThisDeviceHeader,
                  children: [
                    SettingsTile(
                      icon: AppIcons.palette,
                      iconColor: primary,
                      title: l10n.appearance,
                      subtitle: l10n.appearanceSubtitle,
                      onTap: () => AppRoutes.appearanceSettings(context),
                    ),
                    SettingsTile(
                      icon: AppIcons.language,
                      iconColor: primary,
                      title: l10n.appLanguage,
                      subtitle: session.language.label(l10n),
                      onTap: () => _openLanguage(context),
                    ),
                    if (signedIn && notifications != null)
                      SettingsTile(
                        icon: AppIcons.bell,
                        iconColor: primary,
                        title: l10n.notifications,
                        subtitle: l10n.notificationsSubtitle,
                        onTap: () => AppRoutes.notificationSettings(context),
                      ),
                  ],
                ),
                if (signedIn) ...[
                  const SizedBox(height: 20),
                  SettingsSection(
                    title: l10n.aniListAccountHeader,
                    children: [
                      SettingsTile(
                        icon: AppIcons.navListOutline,
                        iconColor: primary,
                        title: l10n.listsSettings,
                        subtitle: l10n.listsSubtitle,
                        onTap: () => AppRoutes.listsSettings(context),
                      ),
                      SettingsTile(
                        icon: AppIcons.animeMangaSettings,
                        iconColor: primary,
                        title: l10n.animeMangaSettings,
                        subtitle: l10n.animeMangaSubtitle,
                        onTap: () => AppRoutes.animeMangaSettings(context),
                      ),
                    ],
                  ),
                ],
                if (signedIn && onOpenMalImport != null) ...[
                  const SizedBox(height: 20),
                  SettingsSection(
                    title: l10n.dataHeader,
                    children: [
                      SettingsTile(
                        icon: AppIcons.download,
                        iconColor: AppTheme.textSecondary,
                        title: l10n.importFromMal,
                        subtitle: AppConfig.isPlayStore
                            ? l10n.xmlFile
                            : l10n.importFromMalSubtitle,
                        onTap: onOpenMalImport,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SettingsSection(
                  title: l10n.aboutHeader,
                  children: [
                    if (update != null)
                      SettingsTile(
                        icon: AppIcons.download,
                        iconColor: primary,
                        title: l10n.updateAvailableTitle,
                        titleColor: primary,
                        subtitle: l10n.updateVersion(update.versionName),
                        onTap: () => AppRoutes.appUpdate(context),
                      ),
                    if (onOpenAniXForum != null)
                      SettingsTile(
                        icon: AppIcons.help,
                        iconColor: primary,
                        title: l10n.helpAndSuggestions,
                        subtitle: l10n.helpAndSuggestionsSubtitle,
                        onTap: onOpenAniXForum,
                      ),
                    SettingsTile(
                      icon: AppIcons.info,
                      iconColor: AppTheme.textSecondary,
                      title: AppConfig.appName,
                      subtitle: installed == null
                          ? null
                          : l10n.versionLabel(installed.versionName),
                      onTap: () => AppRoutes.about(context),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                SettingsSection(
                  children: [
                    SettingsTile(
                      icon: AppIcons.logout,
                      iconColor: error,
                      title: signedIn ? l10n.signOut : l10n.leaveGuestMode,
                      titleColor: error,
                      showChevron: false,
                      onTap: () async {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        }
                        await vm.signOut();
                      },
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

class _GuestLoginCard extends StatelessWidget {
  const _GuestLoginCard({required this.authViewModel});

  final AuthViewModel authViewModel;

  @override
  Widget build(BuildContext context) {
    return SolidBlock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.guestMode,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: authViewModel.isLoading
                ? null
                : () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                    authViewModel.launchAniListOAuth();
                  },
            icon: const Icon(AppIcons.login, size: 18),
            label: Text(context.l10n.signInWithAniList),
          ),
        ],
      ),
    );
  }
}
