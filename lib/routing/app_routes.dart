import 'dart:async';

import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/domain/models/anix_announcement.dart';
import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/duo_comparison.dart';
import 'package:anix/domain/models/entry_edit.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/domain/models/series_group.dart';
import 'package:anix/domain/models/suggested_person.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/routing/route_view_model.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/cover_hero.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_announcements_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_mine_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_moderation_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_thread_view_model.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_threads_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/anix_announce_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/anix_announcements_view.dart';
import 'package:anix/ui/features/anix_forum/views/anix_guide_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/anix_mine_view.dart';
import 'package:anix/ui/features/anix_forum/views/anix_moderation_view.dart';
import 'package:anix/ui/features/anix_forum/views/anix_thread_view.dart';
import 'package:anix/ui/features/anix_forum/views/anix_threads_view.dart';
import 'package:anix/ui/features/anix_forum/views/anix_write_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_kept_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:anix/ui/features/app_update/views/app_update_sheet.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/onboarding_view.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/discover/view_models/studio_titles_view_model.dart';
import 'package:anix/ui/features/discover/views/airing_calendar_view.dart';
import 'package:anix/ui/features/discover/views/discover_browse_view.dart';
import 'package:anix/ui/features/discover/views/studio_titles_view.dart';
import 'package:anix/ui/features/duo/view_models/duo_card_view_model.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/duo_card_sheet.dart';
import 'package:anix/ui/features/duo/views/duo_view.dart';
import 'package:anix/ui/features/feed/view_models/activity_replies_view_model.dart';
import 'package:anix/ui/features/feed/view_models/friends_view_model.dart';
import 'package:anix/ui/features/feed/view_models/user_search_view_model.dart';
import 'package:anix/ui/features/feed/views/activity_replies_sheet.dart';
import 'package:anix/ui/features/feed/views/friends_lists_sheet.dart';
import 'package:anix/ui/features/feed/views/friends_sheet.dart';
import 'package:anix/ui/features/feed/views/linked_activity_sheet.dart';
import 'package:anix/ui/features/feed/views/user_search_sheet.dart';
import 'package:anix/ui/features/forum/view_models/forum_thread_view_model.dart';
import 'package:anix/ui/features/forum/view_models/forum_threads_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_episodes_view.dart';
import 'package:anix/ui/features/forum/views/forum_thread_view.dart';
import 'package:anix/ui/features/forum/views/forum_threads_view.dart';
import 'package:anix/ui/features/legal/views/legal_view.dart';
import 'package:anix/ui/features/legal/views/posting_terms_sheet.dart';
import 'package:anix/ui/features/media_detail/view_models/media_characters_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_staff_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_characters_view.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_view.dart';
import 'package:anix/ui/features/media_detail/views/media_staff_view.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/title_sheet_view_model.dart';
import 'package:anix/ui/features/my_list/views/edit_entry_sheet.dart';
import 'package:anix/ui/features/my_list/views/entry_score_sheet.dart';
import 'package:anix/ui/features/my_list/views/entry_status_sheet.dart';
import 'package:anix/ui/features/my_list/views/series_page_route.dart';
import 'package:anix/ui/features/my_list/views/series_view.dart';
import 'package:anix/ui/features/my_list/views/title_sheet.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sheet_frame.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_pace.dart';
import 'package:anix/ui/features/news/views/news_view.dart';
import 'package:anix/ui/features/notifications/views/notification_settings_view.dart';
import 'package:anix/ui/features/notifications/views/notifications_view.dart';
import 'package:anix/ui/features/people/view_models/character_detail_view_model.dart';
import 'package:anix/ui/features/people/view_models/staff_detail_view_model.dart';
import 'package:anix/ui/features/people/views/character_detail_sheet.dart';
import 'package:anix/ui/features/people/views/staff_detail_sheet.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:anix/ui/features/profile/view_models/person_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_connections_view_model.dart';
import 'package:anix/ui/features/profile/view_models/user_profile_view_model.dart';
import 'package:anix/ui/features/profile/views/about_settings_view.dart';
import 'package:anix/ui/features/profile/views/anime_manga_settings_view.dart';
import 'package:anix/ui/features/profile/views/appearance_settings_view.dart';
import 'package:anix/ui/features/profile/views/default_order_settings_view.dart';
import 'package:anix/ui/features/profile/views/import_mal_sheet.dart';
import 'package:anix/ui/features/profile/views/lists_settings_view.dart';
import 'package:anix/ui/features/profile/views/person_list_view.dart';
import 'package:anix/ui/features/profile/views/settings_view.dart';
import 'package:anix/ui/features/profile/views/user_connections_sheet.dart';
import 'package:anix/ui/features/profile/views/user_profile_view.dart';
import 'package:anix/ui/features/reviews/view_models/review_view_model.dart';
import 'package:anix/ui/features/reviews/view_models/reviews_view_model.dart';
import 'package:anix/ui/features/reviews/views/post_image_view.dart';
import 'package:anix/ui/features/reviews/views/review_view.dart';
import 'package:anix/ui/features/reviews/views/reviews_view.dart';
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
        OnboardingViewModel(mediaRepository: context.read())..loadTitles(),
    builder: (context, viewModel) =>
        OnboardingView(viewModel: viewModel, authViewModel: context.read()),
  );

  /// What is new in this version, over the app, which loads meanwhile. It is
  /// there from the first frame, and leaves down the screen.
  static Future<void> news(BuildContext context) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      transitionDuration: Duration.zero,
      reverseTransitionDuration: AppMotion.of(
        context,
        const Duration(milliseconds: 260),
      ),
      pageBuilder: (_, _, _) => const NewsView(),
      transitionsBuilder: (_, animation, _, child) =>
          SlideTransition(position: animation.drive(_fromBelow), child: child),
    ),
  );

  static final _fromBelow = Tween(
    begin: const Offset(0, 1),
    end: Offset.zero,
  ).chain(CurveTween(curve: Curves.easeOutCubic));

  static Future<void> mediaDetail(BuildContext context, Media media) {
    final coverHeroTag = CoverHero.tagFor(media.bestCover);
    return _pushWithViewModel(
      context,
      create: (context) => MediaDetailViewModel(
        mediaRepository: context.read(),
        userRepository: context.read(),
        reviewRepository: context.read(),
        forumRepository: context.read(),
        streamingLinks: context.read(),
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

  /// Every character of [media]; [voiceLanguage] is the one its page shows.
  static Future<void> mediaCharacters(
    BuildContext context,
    Media media, {
    String? voiceLanguage,
  }) => _pushWithViewModel(
    context,
    create: (context) => MediaCharactersViewModel(
      repository: context.read(),
      mediaId: media.id,
      voiceLanguage: voiceLanguage,
    )..load(),
    builder: (context, viewModel) =>
        MediaCharactersView(viewModel: viewModel, mediaId: media.id),
  );

  /// Everyone who made [media].
  static Future<void> mediaStaff(BuildContext context, Media media) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            MediaStaffViewModel(repository: context.read(), mediaId: media.id)
              ..load(),
        builder: (context, viewModel) =>
            MediaStaffView(viewModel: viewModel, mediaId: media.id),
      );

  /// What a studio or producer worked on.
  static Future<void> studio(BuildContext context, MediaStudio studio) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            StudioTitlesViewModel(repository: context.read(), studio: studio)
              ..load(),
        builder: (context, viewModel) => StudioTitlesView(
          viewModel: viewModel,
          myListViewModel: context.read(),
        ),
      );

  /// Every discussion of [media] on AniList's forum.
  static Future<void> forumThreads(BuildContext context, Media media) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            ForumThreadsViewModel(repository: context.read(), mediaId: media.id)
              ..load(),
        builder: (context, viewModel) => ForumThreadsView(viewModel: viewModel),
      );

  /// The discussions of every episode and chapter.
  static Future<void> forumEpisodes(BuildContext context) => _pushWithViewModel(
    context,
    create: (context) =>
        ForumThreadsViewModel(repository: context.read())..load(),
    builder: (context, viewModel) => ForumEpisodesView(viewModel: viewModel),
  );

  /// [thread] to read, with its comments. One without a title is loaded by
  /// its id; [commentId] shows only the conversation it is in, at first.
  static Future<void> forumThread(
    BuildContext context,
    ForumThread thread, {
    int? commentId,
  }) => _pushWithViewModel(
    context,
    create: (context) => ForumThreadViewModel(
      repository: context.read(),
      authViewModel: context.read(),
      thread: thread,
      commentId: commentId,
    )..load(),
    builder: (context, viewModel) => ForumThreadView(viewModel: viewModel),
  );

  /// The threads of [type] in AniX's own forum.
  static Future<void> aniXThreads(BuildContext context, AniXThreadType type) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            AniXThreadsViewModel(repository: context.read(), type: type)
              ..load(),
        builder: (context, viewModel) => AniXThreadsView(
          viewModel: viewModel,
          forumViewModel: context.read(),
        ),
      );

  /// A thread of AniX's own forum; [thread] is what a list showed of it.
  static Future<void> aniXThread(
    BuildContext context,
    int threadId, {
    AniXThread? thread,
  }) => _pushWithViewModel(
    context,
    create: (context) => AniXThreadViewModel(
      repository: context.read(),
      authViewModel: context.read(),
      profileViewModel: context.read(),
      threadId: threadId,
      thread: thread,
    )..load(),
    builder: (context, viewModel) => AniXThreadView(viewModel: viewModel),
  );

  /// What the viewer wrote in AniX's own forum.
  static Future<void> aniXMine(BuildContext context) => _pushWithViewModel(
    context,
    create: (context) => AniXMineViewModel(repository: context.read())..load(),
    builder: (context, viewModel) => AniXMineView(viewModel: viewModel),
  );

  /// What waits for AniX, on a phone that moderates.
  static Future<void> aniXModeration(BuildContext context) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            AniXModerationViewModel(repository: context.read())..load(),
        builder: (context, viewModel) =>
            AniXModerationView(viewModel: viewModel),
      );

  /// What AniX announced in its own forum.
  static Future<void> aniXAnnouncements(BuildContext context) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            AniXAnnouncementsViewModel(repository: context.read())..load(),
        builder: (context, viewModel) => AniXAnnouncementsView(
          viewModel: viewModel,
          forumViewModel: context.read(),
        ),
      );

  /// Writes an announcement on a phone that speaks for AniX, or [corrects]
  /// one.
  static Future<void> announceAsAniX(
    BuildContext context, {
    AniXAnnouncement? corrects,
  }) async {
    final published = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) =>
          AniXAnnounceSheet(viewModel: context.read(), corrects: corrects),
    );
    if (published != true || !context.mounted) return;
    showAppSnackBar(
      context,
      corrects == null ? context.l10n.aniXAnnounced : context.l10n.aniXSaved,
      type: AppSnackBarType.success,
    );
  }

  /// What AniX's own forum is for.
  static Future<void> aniXGuide(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const AniXGuideSheet(),
      );

  /// Writes a new thread in AniX's own forum, about [type] when the place it
  /// comes from says it, then says it was sent and leads to it.
  static Future<void> writeToAniX(
    BuildContext context, {
    AniXThreadType? type,
    bool isPrivate = false,
  }) async {
    final viewModel = context.read<AniXForumViewModel>();
    if (!viewModel.isSignedIn) {
      showAppSnackBar(context, context.l10n.aniXSignIn);
      return;
    }
    if (viewModel.isTeam) {
      showAppSnackBar(context, context.l10n.aniXTeamOnly);
      return;
    }
    if (isPrivate) {
      viewModel.keepDraft(viewModel.draft.copyWith(isPrivate: true));
    }
    final threadId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AniXWriteSheet(
        viewModel: viewModel,
        type: type,
        ensureTermsAccepted: ensureAniXTermsAccepted,
      ),
    );
    if (threadId == null || !context.mounted) return;
    final l10n = context.l10n;
    final opens = await showAniXNotice(
      context,
      pose: SuriPose.postSent,
      title: l10n.aniXSentTitle,
      message: viewModel.sentPrivately
          ? l10n.aniXSentPrivate
          : l10n.aniXSentPublic,
      actionLabel: l10n.aniXSeeMine,
    );
    if (opens && context.mounted) await aniXThread(context, threadId);
  }

  /// A picture of someone's post by itself.
  static Future<void> postImage(BuildContext context, String url) =>
      _push(context, (_) => PostImageView(url: url));

  /// Every review of [media].
  static Future<void> reviews(BuildContext context, Media media) =>
      _pushWithViewModel(
        context,
        create: (context) =>
            ReviewsViewModel(repository: context.read(), mediaId: media.id)
              ..load(),
        builder: (context, viewModel) =>
            ReviewsView(viewModel: viewModel, media: media),
      );

  /// [review] of [media] to read; its text loads there.
  static Future<void> review(
    BuildContext context,
    MediaReview review,
    Media media,
  ) => _pushWithViewModel(
    context,
    create: (context) => ReviewViewModel(
      repository: context.read(),
      authViewModel: context.read(),
      review: review,
      mediaId: media.id,
    )..load(),
    builder: (context, viewModel) =>
        ReviewView(viewModel: viewModel, media: media),
  );

  /// The page of a series the user's list groups.
  /// Grows out of the card [context] is in, when it is in one ([SeriesSpots]).
  static Future<void> series(BuildContext context, SeriesGroup group) =>
      Navigator.of(context).push<void>(
        SeriesPageRoute(
          group: group,
          from: SeriesSpots.maybeOf(context),
          animated: !MediaQuery.disableAnimationsOf(context),
          pace: context.read<SeriesGroupsViewModel>().markOpened(group)
              ? SeriesPace.full
              : SeriesPace.brief,
          builder: (context) => SeriesView(
            group: group,
            groupsViewModel: context.read(),
            myListViewModel: context.read(),
          ),
        ),
      );

  /// The list-entry editor for [media] (add when [existingEntry] is null).
  /// Opens at once: the parts the viewer scores by come in when known;
  /// [onOpenDetails] adds the "Open page" button.
  static Future<void> editEntry(
    BuildContext context, {
    required Media media,
    MediaListEntry? existingEntry,
    VoidCallback? onOpenDetails,
  }) async {
    final MyListViewModel myListViewModel = context.read();
    final categories = _scoringCategories(context, media.type);
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditEntrySheet(
        media: media,
        existingEntry: existingEntry,
        myListViewModel: myListViewModel,
        scoreFormat: ScoreScale.format,
        scoringCategories: categories,
        onOpenDetails: onOpenDetails,
      ),
    );
  }

  /// The sheet of a title of the viewer's, in the list: what was
  /// changed there, for the list to save, and how it closed.
  static Future<
    ({EntryEdit edit, List<String> categories, TitleSheetExit? exit})
  >
  titleSheet(BuildContext context, MediaListEntry entry) async {
    final categories = _scoringCategories(context, entry.media.type);
    late final TitleSheetViewModel viewModel;
    final exit = await showMyListSheet<TitleSheetExit>(
      context,
      (_) => RouteViewModel(
        create: (context) => viewModel = TitleSheetViewModel(
          entry: entry,
          list: context.read(),
          onChanged: context.read<ListMoves>().preview,
          scoringCategories: categories,
        ),
        builder: (_, viewModel) => TitleSheet(viewModel: viewModel),
      ),
    );
    if (viewModel.pending.score != null) await viewModel.ready;
    return (
      edit: viewModel.pending,
      categories: viewModel.categories,
      exit: exit,
    );
  }

  /// What the viewer scores titles of [type] by, when by parts: at once if
  /// already known, else read once a session.
  static FutureOr<List<String>> _scoringCategories(
    BuildContext context,
    MediaType type,
  ) {
    final AuthViewModel authViewModel = context.read();
    final AccountOptionsViewModel accountOptions = context.read();
    List<String> known() {
      final options = accountOptions.options;
      final scoring = type == MediaType.manga
          ? options?.mangaScoring
          : options?.animeScoring;
      return scoring != null &&
              scoring.enabled &&
              AdvancedScoring.supports(ScoreScale.format)
          ? scoring.categories
          : const [];
    }

    if (accountOptions.options != null ||
        !authViewModel.session.isAuthenticated) {
      return known();
    }
    return accountOptions.load().then((_) => known());
  }

  /// The list picked for [media]; null when none was, or when the whole form
  /// was opened from there instead.
  static Future<MediaListStatus?> entryStatus(
    BuildContext context, {
    required Media media,
    MediaListEntry? entry,
  }) async {
    final choice = await showEntryStatusSheet(
      context,
      type: media.type,
      current: entry?.status,
    );
    if (choice == null) return null;
    if (choice.status == null && context.mounted) {
      await editEntry(context, media: media, existingEntry: entry);
    }
    return choice.status;
  }

  /// The new score of [entry]; null when it stays. Who scores by parts gets
  /// the whole form, which has them.
  static Future<double?> entryScore(
    BuildContext context,
    MediaListEntry entry,
  ) async {
    final categories = await _scoringCategories(context, entry.media.type);
    if (!context.mounted) return null;
    if (categories.isNotEmpty) {
      await editEntry(context, media: entry.media, existingEntry: entry);
      return null;
    }
    return showEntryScoreSheet(
      context,
      title: entry.media.title.userPreferred,
      scoreFormat: ScoreScale.format,
      score: entry.score,
    );
  }

  /// Someone's list, on a page of its own. From their profile
  /// ([isOverProfile]), their picture goes back to it.
  static Future<void> personList(
    BuildContext context,
    String username, {
    String? avatarUrl,
    bool isOverProfile = false,
  }) => _pushWithViewModel(
    context,
    create: (context) => PersonListViewModel(
      username: username,
      userRepository: context.read(),
      mediaRepository: context.read(),
      authViewModel: context.read(),
      myList: context.read(),
    ),
    builder: (context, viewModel) => PersonListView(
      viewModel: viewModel,
      avatarUrl: avatarUrl,
      onOpenProfile: isOverProfile
          ? () => Navigator.of(context).pop()
          : () => userProfile(context, username, isOverList: true),
    ),
  );

  static Future<void> userProfile(
    BuildContext context,
    String username, {
    bool isOverList = false,
  }) {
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
        isOverList: isOverList,
      ),
    );
  }

  static Future<void> duo(BuildContext context, String targetUsername) {
    return _pushWithViewModel(
      context,
      create: (context) => DuoViewModel(
        userRepository: context.read(),
        mediaRepository: context.read(),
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
      isScrollControlled: true,
      builder: (_) => AppUpdateSheet(viewModel: context.read()),
    );
  }

  static Future<void> airingCalendar(BuildContext context) {
    // Asked for before the screen is built: Explore listens to it too, and
    // cannot be told while widgets are being built.
    final discoverViewModel = context.read<DiscoverViewModel>();
    unawaited(discoverViewModel.loadAiringSchedule());
    return _push(
      context,
      (context) => AiringCalendarView(
        discoverViewModel: discoverViewModel,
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
  /// the first page arrives. Or those of the genre or tag [name].
  static Future<void> discoverBrowse(
    BuildContext context, {
    required DiscoverBrowseKind kind,
    required MediaType? type,
    String name = '',
    List<Media> initialItems = const [],
  }) {
    return _pushWithViewModel(
      context,
      create: (context) => DiscoverBrowseViewModel(
        mediaRepository: context.read(),
        kind: kind,
        type: type,
        name: name,
        initialItems: initialItems,
      ),
      builder: (context, viewModel) => DiscoverBrowseView(
        viewModel: viewModel,
        myListViewModel: context.read(),
      ),
    );
  }

  /// A character's sheet. [fromMediaId] is the title whose page is already
  /// open below, [isSharedFavourite] whether the viewer and the person whose
  /// profile this is both like them.
  static Future<void> character(
    BuildContext context,
    UserCharacterFavourite character, {
    bool isSharedFavourite = false,
    int? fromMediaId,
  }) {
    return _showProfileSheet(
      context,
      RouteViewModel(
        create: (context) => CharacterDetailViewModel(
          userRepository: context.read(),
          authViewModel: context.read(),
          characterId: character.id,
        ),
        builder: (_, viewModel) => CharacterDetailSheet(
          viewModel: viewModel,
          character: character,
          isSharedFavourite: isSharedFavourite,
          onSelectMedia: (media) => _otherMedia(context, media, fromMediaId),
          onSelectStaff: (person) =>
              staff(context, person, fromMediaId: fromMediaId),
          onOpenLink: (url) =>
              LinkRoutes.open(context, url, fromMediaId: fromMediaId),
          onOpenSite: (url) => openExternalLink(context, url),
        ),
      ),
    );
  }

  /// The sheet of someone who makes titles: voice actor, director, author…
  static Future<void> staff(
    BuildContext context,
    UserStaffFavourite person, {
    int? fromMediaId,
  }) {
    return _showProfileSheet(
      context,
      RouteViewModel(
        create: (context) => StaffDetailViewModel(
          userRepository: context.read(),
          authViewModel: context.read(),
          staffId: person.id,
        ),
        builder: (_, viewModel) => StaffDetailSheet(
          viewModel: viewModel,
          person: person,
          onSelectMedia: (media) => _otherMedia(context, media, fromMediaId),
          onSelectCharacter: (other) =>
              character(context, other, fromMediaId: fromMediaId),
          onOpenLink: (url) =>
              LinkRoutes.open(context, url, fromMediaId: fromMediaId),
          onOpenSite: (url) => openExternalLink(context, url),
        ),
      ),
    );
  }

  static void _otherMedia(BuildContext context, Media media, int? fromMediaId) {
    if (media.id != fromMediaId) mediaDetail(context, media);
  }

  /// Settings. An AniList account setting saved there changes what AniList
  /// answers with, so once Settings has closed the app reloads its data.
  static Future<void> settings(
    BuildContext context, {
    VoidCallback? onOpenMalImport,
    VoidCallback? onOpenAniXForum,
  }) async {
    final auth = context.read<AuthViewModel>();
    final accountOptions = context.read<AccountOptionsViewModel>();
    final route = MaterialPageRoute<void>(
      builder: (context) => SettingsView(
        authViewModel: context.read(),
        appUpdateViewModel: context.read(),
        notificationsViewModel: context.read(),
        onOpenMalImport: onOpenMalImport,
        onOpenAniXForum: onOpenAniXForum,
      ),
    );
    unawaited(Navigator.of(context).push(route));
    // Not under its closing animation: what shows the old data starts over.
    await route.completed;
    if (await accountOptions.takeNeedsReload()) await auth.reloadAccountData();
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

  /// The same for AniX's own forum, which keeps things AniList doesn't.
  static Future<bool> ensureAniXTermsAccepted(BuildContext context) async {
    final AniXForumViewModel forum = context.read();
    if (await forum.termsAccepted()) return true;
    if (!context.mounted) return false;
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) => PostingTermsSheet(
        message: context.l10n.aniXTermsMessage,
        onOpenTerms: () => legal(sheetContext, LegalDocument.terms),
        onOpenPrivacy: () => legal(sheetContext, LegalDocument.privacy),
        onOpenKept: () => showModalBottomSheet<void>(
          context: sheetContext,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => const AniXKeptSheet(),
        ),
      ),
    );
    if (accepted != true) return false;
    await forum.acceptTerms();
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
      (context) => AppearanceSettingsView(
        authViewModel: context.read(),
        myListViewModel: context.read(),
      ),
    );
  }

  /// The activity with that id, loaded in its sheet.
  static Future<void> activityById(BuildContext context, int id) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => LinkedActivitySheet(
          load: () =>
              context.read<NotificationRepository>().getActivityById(id),
          builder: (item) => _activitySheet(
            item,
            onSelectUser: (name) => userProfile(context, name),
            onSelectMedia: (media) => mediaDetail(context, media),
          ),
        ),
      );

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
      builder: (_) => _activitySheet(
        item,
        canDelete: canDelete,
        onSelectUser: onSelectUser,
        onSelectMedia: onSelectMedia,
      ),
    );
  }

  static Widget _activitySheet(
    FeedActivityItem item, {
    bool canDelete = false,
    ValueChanged<String>? onSelectUser,
    ValueChanged<Media>? onSelectMedia,
  }) => RouteViewModel(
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
  );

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

  /// Whose list to open, out of who the viewer follows; it takes the sheet's
  /// place.
  static Future<void> friendsLists(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: HorizonColors.menu,
      builder: (sheet) => RouteViewModel(
        create: (context) => FriendsViewModel(
          userRepository: context.read(),
          authViewModel: context.read(),
          titleIds: () => const [],
        ),
        builder: (_, viewModel) => FriendsListsSheet(
          viewModel: viewModel,
          feedViewModel: context.read(),
          onOpen: (friend) {
            Navigator.of(sheet).pop();
            personList(context, friend.name, avatarUrl: friend.avatarUrl);
          },
          onFindPeople: () {
            Navigator.of(sheet).pop();
            friends(context, startsAtDiscover: true);
          },
        ),
      ),
    );
  }

  /// Who the viewer follows and people to follow; profiles open over it.
  static Future<void> friends(
    BuildContext context, {
    bool startsAtDiscover = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => RouteViewModel(
        create: (context) {
          final list = context.read<MyListViewModel>();
          return FriendsViewModel(
            userRepository: context.read(),
            authViewModel: context.read(),
            titleIds: () => SuggestedPerson.titlesToMatch([
              for (final type in MediaType.values) ...list.entriesFor(type),
            ]),
          );
        },
        builder: (context, viewModel) => FriendsSheet(
          viewModel: viewModel,
          feedViewModel: context.read(),
          onOpenUser: (name) => userProfile(context, name),
          startsAtDiscover: startsAtDiscover,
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
