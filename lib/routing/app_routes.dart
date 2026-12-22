import 'dart:async';

import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/routing/route_view_model.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:anix/ui/features/app_update/views/app_update_sheet.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/onboarding_view.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/views/airing_calendar_view.dart';
import 'package:anix/ui/features/discover/views/discover_browse_view.dart';
import 'package:anix/ui/features/duo/view_models/duo_card_view_model.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/duo_card_sheet.dart';
import 'package:anix/ui/features/duo/views/duo_view.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:anix/ui/features/feed/view_models/user_search_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/user_search_sheet.dart';
import 'package:anix/ui/features/legal/views/legal_view.dart';
import 'package:anix/ui/features/legal/views/posting_terms_sheet.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/edit_entry_sheet.dart';
import 'package:anix/ui/features/notifications/views/notification_settings_view.dart';
import 'package:anix/ui/features/notifications/views/notifications_view.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/view_models/character_detail_view_model.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_connections_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:anix/ui/features/profile/views/about_settings_view.dart';
import 'package:anix/ui/features/profile/views/anime_manga_settings_view.dart';
import 'package:anix/ui/features/profile/views/appearance_settings_view.dart';
import 'package:anix/ui/features/profile/views/character_detail_sheet.dart';
import 'package:anix/ui/features/profile/views/default_order_settings_view.dart';
import 'package:anix/ui/features/profile/views/import_mal_sheet.dart';
import 'package:anix/ui/features/profile/views/lists_settings_view.dart';
import 'package:anix/ui/features/profile/views/settings_view.dart';
import 'package:anix/ui/features/profile/views/user_connections_sheet.dart';
import 'package:anix/ui/features/profile/views/user_profile_view.dart';
import 'package:anix/ui/features/year_recap/view_models/year_card_view_model.dart';
import 'package:anix/ui/features/year_recap/views/year_card_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// The only place that opens screens, and sheets that need their own
/// ViewModel or are opened from more than one feature.
///
/// Each method builds the screen, and its own ViewModel when it has one, from
/// the providers above the navigator (`AniXApp` and `SessionScope`), so views
/// never hold repositories or forward shared ViewModels just to navigate.
/// A screen's own ViewModel is created and disposed by its route
/// (`RouteViewModel`); the screen itself must not dispose it.
abstract final class AppRoutes {
  /// The signed-out root screen (not pushed: `app.dart` shows it as `home`).
  static Widget onboarding() => RouteViewModel(
    create: (context) =>
        OnboardingViewModel(mediaRepository: context.read())..loadCovers(),
    builder: (context, viewModel) =>
        OnboardingView(viewModel: viewModel, authViewModel: context.read()),
  );

  static Future<void> mediaDetail(BuildContext context, Media media) {
    final coverHeroTag = CoverHero.tagFor(media.bestCover);
    return _pushWithViewModel(
      context,
      create: (context) => MediaDetailViewModel(
        mediaRepository: context.read(),
        userRepository: context.read(),
        authViewModel: context.read(),
        initialMedia: media,
      ),
      builder: (context, viewModel) => MediaDetailView(
        viewModel: viewModel,
        authViewModel: context.read(),
        myListViewModel: context.read(),
        profileViewModel: context.read(),
        coverHeroTag: coverHeroTag,
      ),
    );
  }

  /// The list-entry editor for [media] (add when [existingEntry] is null).
  /// Loads the viewer's profile first so the score uses their format;
  /// [onOpenDetails] adds the "Open page" button.
  static Future<void> editEntry(
    BuildContext context, {
    required Media media,
    MediaListEntry? existingEntry,
    VoidCallback? onOpenDetails,
  }) async {
    final ProfileViewModel profileViewModel = context.read();
    final MyListViewModel myListViewModel = context.read();
    final AuthViewModel authViewModel = context.read();
    final AccountOptionsViewModel accountOptions = context.read();
    if (authViewModel.session.isAuthenticated) {
      // Both read once a session (score format; advanced scoring).
      await Future.wait([
        if (profileViewModel.profile == null) profileViewModel.loadViewer(),
        if (accountOptions.options == null) accountOptions.load(),
      ]);
      if (!context.mounted) return;
    }
    final scoreFormat =
        profileViewModel.profile?.scoreFormat ?? 'POINT_10_DECIMAL';
    final options = accountOptions.options;
    final scoring = options == null
        ? null
        : media.type == MediaType.manga
        ? options.mangaScoring
        : options.animeScoring;
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditEntrySheet(
        media: media,
        existingEntry: existingEntry,
        myListViewModel: myListViewModel,
        scoreFormat: scoreFormat,
        scoringCategories:
            scoring != null &&
                scoring.enabled &&
                AdvancedScoring.supports(scoreFormat)
            ? scoring.categories
            : const [],
        onOpenDetails: onOpenDetails,
      ),
    );
  }

  static Future<void> userProfile(BuildContext context, String username) {
    return _pushWithViewModel(
      context,
      create: (context) => UserProfileViewModel(
        username: username,
        userRepository: context.read(),
        mediaRepository: context.read(),
        authViewModel: context.read(),
      ),
      builder: (context, viewModel) => UserProfileView(
        viewModel: viewModel,
        authViewModel: context.read(),
        myListViewModel: context.read(),
        profileViewModel: context.read(),
      ),
    );
  }

  static Future<void> duo(BuildContext context, String targetUsername) {
    return _pushWithViewModel(
      context,
      create: (context) => DuoViewModel(
        userRepository: context.read(),
        authViewModel: context.read(),
        targetUsername: targetUsername,
      ),
      builder: (context, viewModel) => DuoView(
        viewModel: viewModel,
        authViewModel: context.read(),
        myListViewModel: context.read(),
      ),
    );
  }

  /// The image that shares [comparison]: previews of each look and the way
  /// out to other apps.
  static Future<void> duoCard(BuildContext context, DuoComparison comparison) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RouteViewModel(
        create: (context) => DuoCardViewModel(
          repository: context.read(),
          comparison: comparison,
        ),
        builder: (context, viewModel) => DuoCardSheet(viewModel: viewModel),
      ),
    );
  }

  /// The picture that shares the viewer's year; [recap] has titles.
  static Future<void> yearCard(
    BuildContext context, {
    required YearRecap recap,
    required UserProfile profile,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RouteViewModel(
        create: (context) => YearCardViewModel(
          repository: context.read(),
          recap: recap,
          profile: profile,
        ),
        builder: (context, viewModel) => YearCardSheet(viewModel: viewModel),
      ),
    );
  }

  static Future<void> notifications(BuildContext context) {
    return _push(
      context,
      (context) => NotificationsView(viewModel: context.read()),
    );
  }

  static Future<void> notificationSettings(BuildContext context) {
    return _push(
      context,
      (context) => NotificationSettingsView(
        viewModel: context.read(),
        phoneNotificationsViewModel: context.read(),
      ),
    );
  }

  static Future<void> about(BuildContext context) {
    return _push(
      context,
      (context) => AboutSettingsView(appUpdateViewModel: context.read()),
    );
  }

  /// The newer-version sheet (app-wide `AppUpdateViewModel`).
  static Future<void> appUpdate(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AppUpdateSheet(viewModel: context.read()),
    );
  }

  static Future<void> airingCalendar(BuildContext context) {
    return _push(
      context,
      (context) => AiringCalendarView(
        discoverViewModel: context.read(),
        authViewModel: context.read(),
        myListViewModel: context.read(),
      ),
    );
  }

  /// The list editor for a cover held down outside the list; asks a guest
  /// to sign in instead.
  static Future<void> quickEdit(BuildContext context, Media media) async {
    final AuthViewModel authViewModel = context.read();
    if (!authViewModel.session.isAuthenticated) {
      showAppSnackBar(context, context.l10n.signInToEditList);
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    final MyListViewModel myListViewModel = context.read();
    await editEntry(
      context,
      media: media,
      existingEntry: myListViewModel.findEntry(media.id),
      onOpenDetails: () {
        if (context.mounted) mediaDetail(context, media);
      },
    );
  }

  /// Every title of one Explore row; [initialItems] (the row's) show until
  /// the first page arrives.
  static Future<void> discoverBrowse(
    BuildContext context, {
    required DiscoverBrowseKind kind,
    required MediaType type,
    List<Media> initialItems = const [],
  }) {
    return _pushWithViewModel(
      context,
      create: (context) => DiscoverBrowseViewModel(
        mediaRepository: context.read(),
        kind: kind,
        type: type,
        initialItems: initialItems,
      ),
      builder: (context, viewModel) => DiscoverBrowseView(
        viewModel: viewModel,
        myListViewModel: context.read(),
      ),
    );
  }

  /// A character picked outside a profile (search suggestions).
  static Future<void> searchedCharacter(
    BuildContext context,
    UserCharacterFavourite character,
  ) {
    return characterDetail(
      context,
      character: character,
      isSharedFavourite: false,
      onSelectMedia: (media) => mediaDetail(context, media),
      onOpenUrl: (url) => openExternalLink(context, url),
    );
  }

  /// Settings. An AniList account setting saved there changes what AniList
  /// answers with, so once Settings has closed the app reloads its data.
  static Future<void> settings(
    BuildContext context, {
    VoidCallback? onOpenMalImport,
  }) async {
    final auth = context.read<AuthViewModel>();
    final accountOptions = context.read<AccountOptionsViewModel>();
    final route = MaterialPageRoute<void>(
      builder: (context) => SettingsView(
        authViewModel: context.read(),
        appUpdateViewModel: context.read(),
        notificationsViewModel: context.read(),
        onOpenMalImport: onOpenMalImport,
      ),
    );
    unawaited(Navigator.of(context).push(route));
    // Once its closing animation is over, nothing uses the old data.
    await route.completed;
    if (accountOptions.takeNeedsReload()) await auth.reloadAccountData();
  }

  static Future<void> animeMangaSettings(BuildContext context) {
    return _push(
      context,
      (context) => AnimeMangaSettingsView(viewModel: context.read()),
    );
  }

  static Future<void> legal(BuildContext context, LegalDocument document) {
    return _push(context, (_) => LegalView(document: document));
  }

  /// Asks for the posting rules the first time the account posts or
  /// comments; false when they were not accepted.
  static Future<bool> ensureTermsAccepted(BuildContext context) async {
    final AuthViewModel auth = context.read();
    if (await auth.postingTermsAccepted()) return true;
    if (!context.mounted) return false;
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => PostingTermsSheet(
        onOpenTerms: () => legal(sheetContext, LegalDocument.terms),
        onOpenPrivacy: () => legal(sheetContext, LegalDocument.privacy),
      ),
    );
    if (accepted != true) return false;
    await auth.acceptPostingTerms();
    return true;
  }

  static Future<void> listsSettings(BuildContext context) {
    return _push(
      context,
      (context) => ListsSettingsView(
        viewModel: context.read(),
        accountOptionsViewModel: context.read(),
      ),
    );
  }

  static Future<void> defaultOrderSettings(BuildContext context) {
    return _push(
      context,
      (context) => DefaultOrderSettingsView(viewModel: context.read()),
    );
  }

  static Future<void> appearanceSettings(BuildContext context) {
    return _push(
      context,
      (context) => AppearanceSettingsView(authViewModel: context.read()),
    );
  }

  static Future<void> activityReplies(
    BuildContext context, {
    required FeedActivityItem item,
    bool canDelete = false,
    ValueChanged<String>? onSelectUser,
    ValueChanged<Media>? onSelectMedia,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RouteViewModel(
        create: (context) => ActivityRepliesViewModel(
          userRepository: context.read(),
          authViewModel: context.read(),
          initialItem: item,
        ),
        builder: (context, viewModel) => ActivityRepliesSheet(
          viewModel: viewModel,
          canDelete: canDelete,
          onSelectUser: onSelectUser,
          onSelectMedia: onSelectMedia,
        ),
      ),
    );
  }

  static Future<void> userSearch(
    BuildContext context, {
    required ValueChanged<String> onSelectProfile,
    required ValueChanged<String> onSelectCompare,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RouteViewModel(
        create: (context) => UserSearchViewModel(
          userRepository: context.read(),
          authViewModel: context.read(),
        ),
        builder: (context, viewModel) => UserSearchSheet(
          viewModel: viewModel,
          onSelectProfile: onSelectProfile,
          onSelectCompare: onSelectCompare,
        ),
      ),
    );
  }

  static Future<void> userConnections(
    BuildContext context, {
    required int userId,
    required String username,
    required int followersCount,
    required int followingCount,
    required bool initialShowFollowers,
    required ValueChanged<String> onSelectProfile,
    required ValueChanged<String> onSelectCompare,
  }) {
    return _showProfileSheet(
      context,
      RouteViewModel(
        create: (context) => UserConnectionsViewModel(
          userRepository: context.read(),
          userId: userId,
          showFollowers: initialShowFollowers,
        ),
        builder: (context, viewModel) => UserConnectionsSheet(
          viewModel: viewModel,
          username: username,
          followersCount: followersCount,
          followingCount: followingCount,
          onSelectProfile: onSelectProfile,
          onSelectCompare: onSelectCompare,
        ),
      ),
    );
  }

  static Future<void> characterDetail(
    BuildContext context, {
    required UserCharacterFavourite character,
    required bool isSharedFavourite,
    required ValueChanged<Media> onSelectMedia,
    required ValueChanged<String> onOpenUrl,
  }) {
    return _showProfileSheet(
      context,
      RouteViewModel(
        create: (context) => CharacterDetailViewModel(
          userRepository: context.read(),
          characterId: character.id,
        ),
        builder: (context, viewModel) => CharacterDetailSheet(
          viewModel: viewModel,
          character: character,
          isSharedFavourite: isSharedFavourite,
          onSelectMedia: onSelectMedia,
          onOpenUrl: onOpenUrl,
        ),
      ),
    );
  }

  static Future<void> _showProfileSheet(BuildContext context, Widget sheet) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => sheet,
    );
  }

  /// Opens the MyAnimeList import sheet; resolves to `true` after an import.
  static Future<bool?> malImport(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      builder: (_) => RouteViewModel(
        create: (context) => ImportMalViewModel(
          importRepository: context.read(),
          authViewModel: context.read(),
        ),
        builder: (context, viewModel) => ImportMalSheet(viewModel: viewModel),
      ),
    );
  }

  static Future<void> _push(BuildContext context, WidgetBuilder builder) {
    return Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: builder));
  }

  static Future<void> _pushWithViewModel<VM extends ChangeNotifier>(
    BuildContext context, {
    required VM Function(BuildContext context) create,
    required Widget Function(BuildContext context, VM viewModel) builder,
  }) {
    return _push(
      context,
      (_) => RouteViewModel<VM>(create: create, builder: builder),
    );
  }
}
