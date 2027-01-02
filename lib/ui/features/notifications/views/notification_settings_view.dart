import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/app_switch_tile.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:anix/ui/features/notifications/views/widgets/phone_notifications_banner.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NotificationSettingsView extends StatefulWidget {
  const NotificationSettingsView({
    super.key,
    required this.viewModel,
    this.phoneNotificationsViewModel,
  });

  final NotificationsViewModel viewModel;
  final PhoneNotificationsViewModel? phoneNotificationsViewModel;

  @override
  State<NotificationSettingsView> createState() =>
      _NotificationSettingsViewState();
}

class _NotificationSettingsViewState extends State<NotificationSettingsView> {
  /// Coming back from Android's settings may have changed the permission.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: () => widget.phoneNotificationsViewModel?.refreshAllowed(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.loadPreferences();
      widget.phoneNotificationsViewModel?.refreshAllowed();
      widget.phoneNotificationsViewModel?.loadAnnouncements();
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _onToggleAiring(bool value) async {
    unawaited(HapticFeedback.selectionClick());
    try {
      await widget.viewModel.toggleAiringNotifications(value);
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

  Future<void> _onToggleOption(String type, bool value) =>
      _onToggleOptions({type: value});

  Future<void> _onToggleOptions(Map<String, bool> updates) async {
    unawaited(HapticFeedback.selectionClick());
    try {
      await widget.viewModel.toggleNotificationOptions(updates);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          context.l10n.notificationPreferencesTitle,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          final vm = widget.viewModel;
          final prefs = vm.preferences;

          if (vm.isLoadingPreferences && prefs == null) {
            return const CoverCardListSkeleton(itemCount: 5);
          }

          if (vm.preferencesError != null && prefs == null) {
            return ErrorEmptyState(
              pose: SuriPose.forError(vm.preferencesError!),
              title: context.l10n.preferencesLoadError,
              message: context.l10n.errorText(vm.preferencesError!),
              actionLabel: context.l10n.tryAgain,
              onAction: () => vm.loadPreferences(force: true),
            );
          }

          if (prefs == null) {
            return const SizedBox.shrink();
          }

          final likesEnabled =
              prefs.isEnabled('ACTIVITY_LIKE') ||
              prefs.isEnabled('ACTIVITY_REPLY_LIKE');

          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                if (widget.phoneNotificationsViewModel != null)
                  PhoneNotificationsBanner(
                    viewModel: widget.phoneNotificationsViewModel!,
                  ),
                SettingsSection(
                  title: context.l10n.animeAndMangaHeader,
                  dividerIndent: 16,
                  children: [
                    _PreferenceSwitchTile(
                      title: context.l10n.notifNewEpisodes,
                      subtitle: context.l10n.notifNewEpisodesSubtitle,
                      value: prefs.airingNotifications,
                      enabled: !vm.isSavingPreferences,
                      onChanged: _onToggleAiring,
                    ),
                    _PreferenceSwitchTile(
                      title: context.l10n.notifRelated,
                      subtitle: context.l10n.notifRelatedSubtitle,
                      value: prefs.isEnabled('RELATED_MEDIA_ADDITION'),
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) =>
                          _onToggleOption('RELATED_MEDIA_ADDITION', v),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SettingsSection(
                  title: context.l10n.socialSectionHeader,
                  dividerIndent: 16,
                  children: [
                    _PreferenceSwitchTile(
                      title: context.l10n.notifReplies,
                      value: prefs.isEnabled('ACTIVITY_REPLY'),
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) => _onToggleOption('ACTIVITY_REPLY', v),
                    ),
                    _PreferenceSwitchTile(
                      title: context.l10n.notifSubscribed,
                      subtitle: context.l10n.notifSubscribedSubtitle,
                      value: prefs.isEnabled('ACTIVITY_REPLY_SUBSCRIBED'),
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) =>
                          _onToggleOption('ACTIVITY_REPLY_SUBSCRIBED', v),
                    ),
                    _PreferenceSwitchTile(
                      title: context.l10n.notifLikes,
                      value: likesEnabled,
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) => _onToggleOptions({
                        'ACTIVITY_LIKE': v,
                        'ACTIVITY_REPLY_LIKE': v,
                      }),
                    ),
                    _PreferenceSwitchTile(
                      title: context.l10n.notifMentions,
                      value: prefs.isEnabled('ACTIVITY_MENTION'),
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) => _onToggleOption('ACTIVITY_MENTION', v),
                    ),
                    _PreferenceSwitchTile(
                      title: context.l10n.notifNewFollowers,
                      value: prefs.isEnabled('FOLLOWING'),
                      enabled: !vm.isSavingPreferences,
                      onChanged: (v) => _onToggleOption('FOLLOWING', v),
                    ),
                  ],
                ),
                if (widget.phoneNotificationsViewModel case final phone?)
                  _AniXSection(viewModel: phone),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// What comes from AniX itself, kept on this phone.
class _AniXSection extends StatelessWidget {
  const _AniXSection({required this.viewModel});

  final PhoneNotificationsViewModel viewModel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: viewModel,
    builder: (context, _) {
      final announcements = viewModel.announcements;
      if (announcements == null) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: SettingsSection(
          title: 'AniX',
          dividerIndent: 16,
          children: [
            _PreferenceSwitchTile(
              title: context.l10n.notifAnnouncements,
              subtitle: context.l10n.notifAnnouncementsSubtitle,
              value: announcements,
              enabled: true,
              onChanged: (value) {
                unawaited(HapticFeedback.selectionClick());
                unawaited(viewModel.setAnnouncements(value));
              },
            ),
          ],
        ),
      );
    },
  );
}

class _PreferenceSwitchTile extends StatelessWidget {
  const _PreferenceSwitchTile({
    required this.title,
    this.subtitle,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppSwitchTile(
      title: title,
      subtitle: subtitle,
      value: value,
      onChanged: enabled ? onChanged : null,
    );
  }
}
