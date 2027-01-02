// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String timeAgoMinutes(int minutes) {
    return '$minutes min ago';
  }

  @override
  String timeAgoHours(int hours) {
    return '${hours}h ago';
  }

  @override
  String timeAgoDays(int days) {
    return '${days}d ago';
  }

  @override
  String deleteActivitiesQuestion(int count) {
    return 'Delete $count activities?';
  }

  @override
  String get deleteActivityQuestion => 'Delete activity?';

  @override
  String get deleteActivitiesExplanation =>
      'This removes the selected activities from AniList.';

  @override
  String get deleteActivityExplanation =>
      'This removes your activity from AniList.';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deleteCommentQuestion => 'Delete comment?';

  @override
  String get deleteCommentExplanation =>
      'This removes your comment from AniList.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get repliesEmptyTitle => 'No comments yet';

  @override
  String get repliesEmptyMessage => 'Be the first to reply to this activity.';

  @override
  String get loadMoreComments => 'Load more comments';

  @override
  String get repliesSignInPrompt =>
      'Sign in with your AniList account to comment.';

  @override
  String get replyHint => 'Write a comment...';

  @override
  String get sendComment => 'Send comment';

  @override
  String get feedStatusPosted => 'Status posted to AniList!';

  @override
  String get activityNotificationsOn => 'Activity notifications on.';

  @override
  String get activityNotificationsOff => 'Activity notifications off.';

  @override
  String get deleteOneActivityFailed => 'Couldn\'t delete 1 activity.';

  @override
  String deleteActivitiesFailed(int count) {
    return 'Couldn\'t delete $count activities.';
  }

  @override
  String get feedTitle => 'Feed';

  @override
  String get feedGuestTitle => 'Social Feed';

  @override
  String get feedGuestMessage =>
      'Sign in with your AniList account to follow what your friends are watching and compare profiles.';

  @override
  String get signInWithAniList => 'Sign in with AniList';

  @override
  String get feedLoadError => 'Couldn\'t load the feed';

  @override
  String get feedEmptyTitle => 'No recent activity';

  @override
  String get feedEmptyMessage =>
      'When people you follow update a list or post, it shows up here.';

  @override
  String get searchUsersTitle => 'Find users';

  @override
  String get searchUsersHint => 'Type an AniList @username...';

  @override
  String get searchUsersIntro =>
      'Search by username to visit a profile, follow or compare tastes.';

  @override
  String get noUsersFound => 'No users found.';

  @override
  String get you => 'You';

  @override
  String get following => 'Following';

  @override
  String animeOnListCount(int count) {
    return '$count anime on list';
  }

  @override
  String get compare => 'Compare';

  @override
  String get oneComment => '1 comment';

  @override
  String commentsCount(int count) {
    return '$count comments';
  }

  @override
  String get deleteActivity => 'Delete activity';

  @override
  String get deleteComment => 'Delete comment';

  @override
  String get findPeople => 'Search';

  @override
  String get activities => 'Activities';

  @override
  String get close => 'Close';

  @override
  String get status => 'Status';

  @override
  String get muteActivity => 'Mute activity';

  @override
  String get followActivity => 'Get notifications for this activity';

  @override
  String feedDeckRowEp(String range) {
    return 'Ep. $range';
  }

  @override
  String feedDeckRowCh(String range) {
    return 'Ch. $range';
  }

  @override
  String feedDeckShowActivities(int count) {
    return 'Show $count activities';
  }

  @override
  String get collapse => 'Collapse';

  @override
  String get feedNoFollowing =>
      'You don\'t follow anyone yet. Tap + to find people on AniList.';

  @override
  String get watchingNow => 'Watching now';

  @override
  String get tryLoadMore => 'Try loading more';

  @override
  String get loadMore => 'Load more';

  @override
  String get notifications => 'Notifications';

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String get oneSelected => '1 selected';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get statusHint => 'Write a status...';

  @override
  String get statusMinLength => 'Min. 5 characters';

  @override
  String get publish => 'Post';

  @override
  String get signInToEditList =>
      'Sign in with your AniList account to add or edit titles.';

  @override
  String get invalidLink => 'Invalid link.';

  @override
  String get openOnAniList => 'Open on AniList';

  @override
  String get favoriteAdd => 'Add to favorites';

  @override
  String get favoriteRemove => 'Remove from favorites';

  @override
  String get signInToFavorite =>
      'Sign in with your AniList account to save favorites.';

  @override
  String get whereToWatch => 'Where to watch';

  @override
  String get whereToRead => 'Where to read';

  @override
  String get linkLanguageArabic => 'Arabic';

  @override
  String get linkLanguageChinese => 'Chinese';

  @override
  String get linkLanguageEnglish => 'English';

  @override
  String get linkLanguageFrench => 'French';

  @override
  String get linkLanguageGerman => 'German';

  @override
  String get linkLanguageItalian => 'Italian';

  @override
  String get linkLanguageJapanese => 'Japanese';

  @override
  String get linkLanguageKorean => 'Korean';

  @override
  String get linkLanguagePortuguese => 'Portuguese';

  @override
  String get linkLanguageSpanish => 'Spanish';

  @override
  String get linkLanguageIndonesian => 'Indonesian';

  @override
  String get linkLanguageRussian => 'Russian';

  @override
  String get linkLanguageThai => 'Thai';

  @override
  String get linkLanguageVietnamese => 'Vietnamese';

  @override
  String get addToList => 'Add to List';

  @override
  String get detailLoadError => 'Couldn\'t load details';

  @override
  String get detailFollowingTitle => 'People you follow';

  @override
  String detailNextEpisode(int episode, String countdown) {
    return 'Episode $episode airs in $countdown';
  }

  @override
  String get staff => 'Staff';

  @override
  String get detailRelations => 'Relations';

  @override
  String get detailRecommendations => 'Recommendations';

  @override
  String get synopsis => 'Synopsis';

  @override
  String get seeLess => 'Show less';

  @override
  String get readMore => 'Read more';

  @override
  String get navList => 'List';

  @override
  String get navExplore => 'Explore';

  @override
  String get navFeed => 'Feed';

  @override
  String get navProfile => 'Profile';

  @override
  String savedToYourList(String title) {
    return '$title saved to your list.';
  }

  @override
  String addToListFailed(String error) {
    return 'Couldn\'t add to list: $error';
  }

  @override
  String get switchUser => 'Switch user';

  @override
  String get duoLoadError => 'Couldn\'t load the comparison';

  @override
  String get activity => 'Activity';

  @override
  String duoTabShared(int count) {
    return 'In Common ($count)';
  }

  @override
  String duoTabExclusive(int count) {
    return 'Exclusive ($count)';
  }

  @override
  String get onYourList => 'On your list';

  @override
  String get duoNoExclusiveTitle => 'No exclusive titles';

  @override
  String get duoNoExclusiveMessage =>
      'Every title from this user is already on your list.';

  @override
  String duoSearchExclusiveHint(String name) {
    return 'Search @$name\'s exclusives...';
  }

  @override
  String get duoFilterExclusive => 'Filter exclusives';

  @override
  String get nothingFound => 'Nothing found';

  @override
  String get nothingFoundHint =>
      'Try clearing the filters or changing the search.';

  @override
  String get save => 'Save';

  @override
  String duoAffinityTitle(int percent) {
    return 'Affinity: $percent%';
  }

  @override
  String get duoAffinityExplanation =>
      'Compares your scores (allowing for who is stricter), genres, titles in common and favorites.';

  @override
  String get duoScoreAlignment => 'Score alignment (45%)';

  @override
  String duoScoreAlignmentDetail(int relative, int direct) {
    return 'Relative: $relative% • Direct: $direct%';
  }

  @override
  String get duoGenreProfile => 'Genre profile (25%)';

  @override
  String get noData => 'No data';

  @override
  String get duoActiveOverlap => 'Active overlap (20%)';

  @override
  String duoActiveOverlapDetail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active titles in common',
      one: '1 active title in common',
    );
    return '$_temp0';
  }

  @override
  String get duoCommitmentFavorites => 'Commitment & favorites (10%)';

  @override
  String duoSharedFavorites(int count) {
    return '$count favorite(s) in common';
  }

  @override
  String get duoClashes => 'Clashes (high score vs dropped)';

  @override
  String get duoSharedMean => 'Shared mean (0–10 scale)';

  @override
  String scoreVsScore(String mine, String theirs) {
    return '$mine vs $theirs';
  }

  @override
  String get watchingTogether => 'Watching together';

  @override
  String get readingTogether => 'Reading together';

  @override
  String get affinity => 'Affinity';

  @override
  String get inCommon => 'In common';

  @override
  String get inScores => 'In scores';

  @override
  String get duoMostWatchedTogether => 'Most watched together: ';

  @override
  String get clear => 'Clear';

  @override
  String get format => 'Format';

  @override
  String get all => 'All';

  @override
  String get genre => 'Genre';

  @override
  String get duoNoFiltersAvailable =>
      'No format or genre available for this list.';

  @override
  String get applyFilters => 'Apply filters';

  @override
  String get viewMode => 'View';

  @override
  String get noScore => 'No score';

  @override
  String duoCompletedWithTotal(int total, String unit) {
    return 'Completed ($total $unit)';
  }

  @override
  String get completed => 'Completed';

  @override
  String get planning => 'Planning';

  @override
  String pausedProgress(int progress, String unit) {
    return 'Paused • $progress $unit';
  }

  @override
  String droppedProgress(int progress, String unit) {
    return 'Dropped • $progress $unit';
  }

  @override
  String get duoNoSharedTitle => 'No titles in common';

  @override
  String get duoNoSharedMessage =>
      'No titles in common were found between the lists.';

  @override
  String get duoSearchSharedHint => 'Search in common...';

  @override
  String get duoFilterShared => 'Filter in common';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get weekdayMonShort => 'Mon';

  @override
  String get weekdayTueShort => 'Tue';

  @override
  String get weekdayWedShort => 'Wed';

  @override
  String get weekdayThuShort => 'Thu';

  @override
  String get weekdayFriShort => 'Fri';

  @override
  String get weekdaySatShort => 'Sat';

  @override
  String get weekdaySunShort => 'Sun';

  @override
  String get calendar => 'Calendar';

  @override
  String get myList => 'My List';

  @override
  String get calendarLoadError => 'Couldn\'t load the calendar';

  @override
  String get calendarNoFilteredReleases => 'No filtered releases';

  @override
  String get calendarNothingFromList =>
      'No anime from your list airs an episode on this day.';

  @override
  String get calendarNothingScheduled => 'No episodes scheduled for this day.';

  @override
  String get refresh => 'Refresh';

  @override
  String get exploreTitle => 'Explore';

  @override
  String get searchAnimeHint => 'Search anime...';

  @override
  String get searchMangaHint => 'Search manga...';

  @override
  String get searchTitlesHint => 'Search anime and manga...';

  @override
  String get mediaType => 'Type';

  @override
  String get filters => 'Filters';

  @override
  String get sortAndFilter => 'Sort and filter';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get couldNotLoad => 'Couldn\'t load';

  @override
  String get trendingNow => 'Trending now';

  @override
  String seasonTitle(String season, int year) {
    return 'Season: $season $year';
  }

  @override
  String seasonName(String season, int year) {
    return '$season $year';
  }

  @override
  String becauseYouLiked(String title) {
    return 'Because you liked $title';
  }

  @override
  String get previousSeason => 'Previous season';

  @override
  String get nextSeason => 'Next season';

  @override
  String get searchThisList => 'Search this list';

  @override
  String premieresOn(String date) {
    return 'Premieres $date';
  }

  @override
  String get topRated => 'Top rated';

  @override
  String get searchError => 'Search error';

  @override
  String get noResults => 'No results';

  @override
  String get noResultsHint =>
      'Try different search terms or remove some filters.';

  @override
  String get sortBy => 'Sort by';

  @override
  String get genres => 'Genres';

  @override
  String get year => 'Year';

  @override
  String get anyYear => 'Any year';

  @override
  String get applyFiltersTitle => 'Apply Filters';

  @override
  String welcomeHi(String name) {
    return 'Hi, $name!';
  }

  @override
  String welcomeList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'I brought your $count titles. How do you want to see them?',
      one: 'I brought your title. How do you want to see it?',
    );
    return '$_temp0';
  }

  @override
  String get welcomeKeep => 'Looks good';

  @override
  String welcomeNew(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get welcomeNewMessage =>
      'Found one you\'ve already seen?\nTap it and your list begins.';

  @override
  String get welcomeGotIt => 'Got it';

  @override
  String get welcomeFromMal => 'I use MyAnimeList';

  @override
  String get welcomeBar => 'And the bar down here?';

  @override
  String get welcomeBarMessage => 'You can change it later in the settings.';

  @override
  String get welcomeAlerts => 'Want to be notified?';

  @override
  String get welcomeAlertsMessage => 'Turn off the ones you don\'t want.';

  @override
  String get welcomeAlertsEpisodes => 'New episodes';

  @override
  String get welcomeAlertsSeasons => 'New seasons';

  @override
  String get welcomeAlertsSocial => 'Replies and likes';

  @override
  String get welcomeAlertsOn => 'Turn on';

  @override
  String get welcomeAlertsNotNow => 'Not now';

  @override
  String get welcomeAlertsNone => 'Continue without them';

  @override
  String get welcomeSkip => 'Skip';

  @override
  String get listLayoutHeader => 'MY LIST';

  @override
  String get scoreStyleHeader => 'SCORE STYLE';

  @override
  String get navStyleHeader => 'BOTTOM BAR';

  @override
  String get navStyleFloating => 'Floating';

  @override
  String get navStyleFixed => 'Fixed';

  @override
  String get onboardingTrack => 'Track';

  @override
  String get onboardingEpisodes => 'New episodes';

  @override
  String get onboardingCompare => 'Compare';

  @override
  String get onboardingTrackTitle => 'Always know where you left off.';

  @override
  String get onboardingTrackMessage =>
      'Track anime and manga, and pick up right at the next episode or chapter.';

  @override
  String get onboardingEpisodesTitle => 'Be there when it comes out.';

  @override
  String get onboardingEpisodesMessage =>
      'Get a notification when an episode of something you watch comes out.';

  @override
  String get onboardingCompareTitle => 'See how well you two match.';

  @override
  String get onboardingCompareMessage =>
      'Compare your list with a friend’s and see what you have in common.';

  @override
  String onboardingDemoEpisodeOut(int episode) {
    return 'Episode $episode is out';
  }

  @override
  String get onboardingDemoPair => 'You and mika';

  @override
  String onboardingDemoInCommon(int count) {
    return '$count titles in common';
  }

  @override
  String get onboardingContinue => 'Continue with AniList';

  @override
  String get onboardingCreateAccount => 'Create account';

  @override
  String get onboardingJustBrowsing => 'Look around first';

  @override
  String get favoriteInCommon => 'Favorite in common';

  @override
  String favoritesCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString favorites';
  }

  @override
  String get about => 'About';

  @override
  String get mainWorks => 'Main works';

  @override
  String get voicedBy => 'Voiced by';

  @override
  String get voiceRoles => 'Voice roles';

  @override
  String get importFromMal => 'Import from MyAnimeList';

  @override
  String get malProfile => 'MAL profile';

  @override
  String get xmlFile => 'XML file';

  @override
  String get malUserHint => 'MAL user or link';

  @override
  String get search => 'Search';

  @override
  String get overwriteExisting => 'Overwrite existing';

  @override
  String get approximateDates => 'Approximate dates when empty';

  @override
  String importCountTo(int count, String username) {
    return 'Import $count to @$username';
  }

  @override
  String get selectXmlFile => 'Select .xml or .xml.gz';

  @override
  String get importSectionList => 'List';

  @override
  String importFavoritesButton(int count) {
    return 'Import $count favorites';
  }

  @override
  String get back => 'Back';

  @override
  String malProfileSummary(int anime, int manga, int favorites) {
    return '$anime anime • $manga manga • $favorites favorites';
  }

  @override
  String get changeMalProfile => 'Change profile';

  @override
  String get suriAdviceBigList =>
      'Big list! Go through the site: it all goes in at once.';

  @override
  String get suriAdviceSmallList => 'Small list: you can import it right here.';

  @override
  String get importHowLabel => 'How to import the list';

  @override
  String get importPathSiteTitle => 'On the AniList site';

  @override
  String get importPathSiteBody =>
      'It all goes in at once. You save the files and upload them on the site.';

  @override
  String get importPathRecommended => 'Recommended';

  @override
  String get importPathAppTitle => 'In the app';

  @override
  String get importPathAppBody =>
      'Imports right here, without leaving the app.';

  @override
  String importPathAppLimit(int limit, int count) {
    return 'Only for lists of up to $limit items. This one has $count.';
  }

  @override
  String get approximateDatesHint => 'Uses when you added it on MAL';

  @override
  String get favoritesImportedHere => 'Imported here, through the app';

  @override
  String get continueOnSite => 'Continue on the site';

  @override
  String suriSiteFavoritesDone(int count) {
    return '$count favorites imported! Now just upload the files on the site.';
  }

  @override
  String get suriSiteReady => 'Now just upload the files on the site.';

  @override
  String get siteStepSaveFiles => '1. Save the files';

  @override
  String get siteStepUpload => '2. Upload them on the importer';

  @override
  String get siteStepUploadHint =>
      'Sign in, then pick the anime file under Anime and the manga file under Manga.';

  @override
  String get siteFileAnime => 'Anime XML';

  @override
  String get siteFileManga => 'Manga XML';

  @override
  String siteFileEntries(int count) {
    return '$count entries';
  }

  @override
  String get xmlSaved => 'Saved';

  @override
  String favoritesNewSelected(int selected, int total) {
    return '$selected of $total new';
  }

  @override
  String get favoritesNoneNew => 'None new';

  @override
  String suriAdviceApi(int count) {
    return '$count items: small enough to import right here.';
  }

  @override
  String suriAdviceXmlSite(int count) {
    return '$count items! Upload this file on the AniList site: it all goes in at once.';
  }

  @override
  String get suriAdviceNoList =>
      'No public list here, but I can bring your favorites.';

  @override
  String get malSiteOpenImporter => 'Open AniList importer';

  @override
  String get malXmlSaved => 'XML saved. Upload it on the AniList site.';

  @override
  String get malXmlSaveFailed => 'Couldn\'t save the XML file.';

  @override
  String importAnimeLabel(int count) {
    return 'Anime: $count';
  }

  @override
  String importMangaLabel(int count) {
    return 'Manga: $count';
  }

  @override
  String importMalUser(String username) {
    return 'MAL: $username';
  }

  @override
  String get imported => 'Imported';

  @override
  String get skipped => 'Skipped';

  @override
  String get noMatch => 'No match';

  @override
  String get failures => 'Failures';

  @override
  String get importCancelled => 'Import cancelled';

  @override
  String get importInterrupted => 'Import interrupted';

  @override
  String get importFinished => 'Import complete';

  @override
  String get lists => 'Lists';

  @override
  String get favorites => 'Favorites';

  @override
  String detailsCount(int count) {
    return 'Details ($count)';
  }

  @override
  String importNoMatchItem(String name) {
    return '• No match: $name';
  }

  @override
  String importFailedItem(String name) {
    return '• Failed: $name';
  }

  @override
  String get newImport => 'New import';

  @override
  String get done => 'Done';

  @override
  String favoriteAlreadySaved(String label) {
    return '$label • Already saved';
  }

  @override
  String favoriteNoMatch(String label) {
    return '$label • No match';
  }

  @override
  String get anime => 'Anime';

  @override
  String get manga => 'Manga';

  @override
  String get characters => 'Characters';

  @override
  String get studios => 'Studios';

  @override
  String get noRecentActivities => 'No recent activities';

  @override
  String get noPublicActivityInFilter => 'No public activity in this filter.';

  @override
  String get noAnimeStats => 'No anime stats';

  @override
  String get noMangaStats => 'No manga stats';

  @override
  String get noAnimeStatsMessage => 'Add anime to your list to see your stats.';

  @override
  String get noMangaStatsMessage => 'Add manga to your list to see your stats.';

  @override
  String get malImportSynced => 'MAL import synced!';

  @override
  String get couldNotOpenBrowser => 'Couldn\'t open in the browser.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get profileLoadError => 'Couldn\'t load the profile';

  @override
  String get overview => 'Overview';

  @override
  String get stats => 'Stats';

  @override
  String get appearance => 'Appearance';

  @override
  String get importFromMalSubtitle => 'Lists, dates, favorites and XML';

  @override
  String aboutApp(String appName) {
    return 'About $appName';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get signOut => 'Sign Out';

  @override
  String get leaveGuestMode => 'Leave guest mode';

  @override
  String get guestMode => 'Guest Mode';

  @override
  String get dynamicCoverColor => 'Dynamic color from cover';

  @override
  String get dynamicCoverColorSubtitle =>
      'Adapts the anime screen colors to its cover';

  @override
  String get unofficialClient => 'Unofficial AniList client.';

  @override
  String get openAniListInBrowser => 'Open AniList in the browser';

  @override
  String connectionsTitle(String username) {
    return '@$username\'s connections';
  }

  @override
  String followersCount(int count) {
    return 'Followers ($count)';
  }

  @override
  String followingCount(int count) {
    return 'Following ($count)';
  }

  @override
  String get profileNotFound => 'Profile not found';

  @override
  String get monthJanShort => 'Jan';

  @override
  String get monthFebShort => 'Feb';

  @override
  String get monthMarShort => 'Mar';

  @override
  String get monthAprShort => 'Apr';

  @override
  String get monthMayShort => 'May';

  @override
  String get monthJunShort => 'Jun';

  @override
  String get monthJulShort => 'Jul';

  @override
  String get monthAugShort => 'Aug';

  @override
  String get monthSepShort => 'Sep';

  @override
  String get monthOctShort => 'Oct';

  @override
  String get monthNovShort => 'Nov';

  @override
  String get monthDecShort => 'Dec';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noActivity => 'no activity';

  @override
  String get oneActivity => '1 activity';

  @override
  String activitiesCount(int count) {
    return '$count activities';
  }

  @override
  String get activityHistory => 'Activity History';

  @override
  String recentActionsCount(int count) {
    return '$count recent actions';
  }

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get common => 'Common';

  @override
  String get topGenres => 'Top Genres';

  @override
  String get viewStats => 'View stats';

  @override
  String get guest => 'Guest';

  @override
  String get profileGuestMessage =>
      'Sign in with your AniList account to see your profile and stats and sync your lists.';

  @override
  String get followsYou => 'Follows you';

  @override
  String get blockUser => 'Block';

  @override
  String get unblockUser => 'Unblock';

  @override
  String get blocked => 'Blocked';

  @override
  String blockUserQuestion(String name) {
    return 'Block $name?';
  }

  @override
  String unblockUserQuestion(String name) {
    return 'Unblock $name?';
  }

  @override
  String get blockOnSiteExplanation =>
      'This is done on AniList\'s site, while signed in there: on their profile, tap the small arrow at the top left of the banner.';

  @override
  String get report => 'Report';

  @override
  String get reportPostQuestion => 'Report this post?';

  @override
  String get reportOnSiteExplanation =>
      'This is done on AniList\'s site, while signed in there: tap the text of the post, then the exclamation mark (!) that appears on it. AniList\'s moderators read the report.';

  @override
  String sinceYear(int year) {
    return 'Since $year';
  }

  @override
  String get follow => 'Follow';

  @override
  String get showLess => 'Show less';

  @override
  String get readFullBio => 'Read full bio';

  @override
  String get noStatsYet => 'No stats recorded yet.';

  @override
  String titlesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'titles',
      one: 'title',
    );
    return '$_temp0';
  }

  @override
  String chaptersUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'chapters',
      one: 'chapter',
    );
    return '$_temp0';
  }

  @override
  String get titlesLower => 'titles';

  @override
  String daysWithEpisodes(String count) {
    return 'days ($count eps)';
  }

  @override
  String chaptersWithVolumes(String count) {
    return 'ch. ($count vols)';
  }

  @override
  String get meanScoreLower => 'mean score';

  @override
  String get friendScore => 'Friend\'s score';

  @override
  String get score => 'Score';

  @override
  String get clearAll => 'Clear all';

  @override
  String get listLoadError => 'Couldn\'t load the list';

  @override
  String get emptyList => 'Empty list';

  @override
  String get noTitlesMatchFilters => 'No titles match the current filters.';

  @override
  String get noTitlesInStatus => 'No titles in this status.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String removeFilter(String filter) {
    return 'Remove $filter';
  }

  @override
  String get formats => 'Formats';

  @override
  String get iLikedMore => 'I liked more';

  @override
  String get mostLikedMore => 'Most liked more';

  @override
  String youScore(String score) {
    return 'You $score';
  }

  @override
  String avgScore(String score) {
    return 'Avg $score';
  }

  @override
  String get releaseYears => 'Release Years';

  @override
  String get meanScore => 'Mean score';

  @override
  String get scoreDistribution => 'Score Distribution';

  @override
  String get details => 'Details';

  @override
  String get total => 'Total';

  @override
  String titlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles',
      one: '1 title',
    );
    return '$_temp0';
  }

  @override
  String daysWatched(String count) {
    return '$count days watched';
  }

  @override
  String chaptersRead(String count) {
    return '$count chapters read';
  }

  @override
  String hoursAndEpisodes(String hours, String episodes) {
    return '$hours hours • $episodes episodes';
  }

  @override
  String volumesCompleted(String count) {
    return '$count volumes completed';
  }

  @override
  String get meanPerAnime => 'Mean / anime';

  @override
  String get meanPerManga => 'Mean / manga';

  @override
  String get listStatus => 'List Status';

  @override
  String get chapters => 'Chapters';

  @override
  String showMoreCount(int count) {
    return 'Show more (+$count)';
  }

  @override
  String savedTitle(String title) {
    return 'Saved: $title';
  }

  @override
  String get removeFromListQuestion => 'Remove from list?';

  @override
  String removeFromListConfirm(String title) {
    return 'Remove \"$title\" from your AniList list?';
  }

  @override
  String get remove => 'Remove';

  @override
  String get removedFromList => 'Removed from your list.';

  @override
  String get episodesWatched => 'Episodes watched';

  @override
  String get chaptersReadLabel => 'Chapters read';

  @override
  String get setEpisode => 'Set episode';

  @override
  String get setChapter => 'Set chapter';

  @override
  String get volumesRead => 'Volumes read';

  @override
  String get setVolume => 'Set volume';

  @override
  String get rewatches => 'Rewatches';

  @override
  String get rereads => 'Rereads';

  @override
  String get personalNotesHint => 'Personal notes (optional)';

  @override
  String get privateEntry => 'Private entry (hidden from the feed)';

  @override
  String get removeFromList => 'Remove from list';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  @override
  String showTitlesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count titles',
      one: 'Show 1 title',
    );
    return '$_temp0';
  }

  @override
  String movedTo(String title, String status) {
    return '$title moved to $status.';
  }

  @override
  String finishedLeftTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles already finished',
      one: '1 title already finished',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftMessage(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They\'re still in $status',
      one: 'It\'s still in $status',
    );
    return '$_temp0';
  }

  @override
  String finishedLeftAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark as completed',
    );
    return '$_temp0';
  }

  @override
  String get finishedLeftSheetTitle => 'Already finished';

  @override
  String finishedLeftSheetHint(String status) {
    return 'Tap to leave any of them in $status.';
  }

  @override
  String get finishedLeftSheetNote =>
      'The finish date stays empty: nothing will count as finished today.';

  @override
  String finishedLeftConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mark $count as completed',
      one: 'Mark 1 as completed',
    );
    return '$_temp0';
  }

  @override
  String get pickAtLeastOne => 'Pick at least one';

  @override
  String get pickAll => 'Select all';

  @override
  String get pickNone => 'Clear selection';

  @override
  String titlesMovedTo(int count, String status) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles moved to $status.',
      one: '1 title moved to $status.',
    );
    return '$_temp0';
  }

  @override
  String get undo => 'Undo';

  @override
  String nothingFoundFor(String query) {
    return 'Nothing found for \"$query\".';
  }

  @override
  String get viewAnimePage => 'View anime page';

  @override
  String get viewMangaPage => 'View manga page';

  @override
  String get releasing => 'Releasing';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get hiatus => 'Hiatus';

  @override
  String get cancelled => 'Cancelled';

  @override
  String volumesSuffix(int count) {
    return ' • $count vol';
  }

  @override
  String get premieresSoon => 'Premieres soon';

  @override
  String get enterValue => 'Enter a value.';

  @override
  String get invalidNumber => 'Invalid number.';

  @override
  String maxAllowed(int max) {
    return 'Maximum allowed: $max.';
  }

  @override
  String get set => 'Set';

  @override
  String get start => 'Start';

  @override
  String get notificationPreferencesTitle => 'Notification Preferences';

  @override
  String get preferencesLoadError => 'Couldn\'t load preferences';

  @override
  String get animeAndMangaHeader => 'ANIME & MANGA';

  @override
  String get notifNewEpisodes => 'New episodes airing';

  @override
  String get notifNewEpisodesSubtitle =>
      'Notify when an anime from your list airs an episode';

  @override
  String get notifRelated => 'New seasons and related';

  @override
  String get notifRelatedSubtitle =>
      'Notify when a sequel, movie or OVA of something on your list is announced';

  @override
  String get notifReplies => 'Replies to your activities';

  @override
  String get notifSubscribed => 'Activities you follow';

  @override
  String get notifSubscribedSubtitle =>
      'Activities with the bell on in the Feed';

  @override
  String get notifLikes => 'Likes';

  @override
  String get notifMentions => 'Mentions (@you)';

  @override
  String get notifNewFollowers => 'New followers';

  @override
  String get allNotificationsRead => 'All notifications marked as read.';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get notificationPreferences => 'Notification preferences';

  @override
  String get notificationsLoadError => 'Couldn\'t load notifications';

  @override
  String get allCaughtUp => 'All caught up';

  @override
  String get notificationsEmptyMessage =>
      'New episodes, replies, likes and followers will show up here.';

  @override
  String get retryShort => 'Retry';

  @override
  String get timeAgoNow => 'now';

  @override
  String errorRateLimited(int seconds) {
    return 'AniList rate limit reached. Wait ${seconds}s.';
  }

  @override
  String rateLimitWaiting(int seconds) {
    return 'AniList limits requests per minute. Resuming in ${seconds}s…';
  }

  @override
  String get offlineShowingSaved => 'Offline. Showing saved data.';

  @override
  String get errorOffline =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorTimeout => 'AniList took too long to respond. Try again.';

  @override
  String get errorUnreachable => 'Couldn\'t connect to AniList right now.';

  @override
  String get errorSessionExpired =>
      'Session expired or invalid token. Sign in again from Settings.';

  @override
  String errorUnexpectedResponse(int status) {
    return 'Unexpected server response (HTTP $status).';
  }

  @override
  String errorHttp(int status) {
    return 'HTTP error $status while contacting AniList.';
  }

  @override
  String get errorEmptyData => 'AniList returned empty data.';

  @override
  String errorApi(String detail) {
    return 'AniList API error: $detail';
  }

  @override
  String get errorApiGeneric => 'AniList API error.';

  @override
  String get errorEmailNotVerified =>
      'Verify your AniList account email to post statuses.';

  @override
  String get errorPostingTooFast => 'Wait a bit before posting another status.';

  @override
  String get errorSecureStorage =>
      'Couldn\'t store your credentials securely on this device.';

  @override
  String get errorSignOut => 'Couldn\'t sign out securely.';

  @override
  String get errorInvalidToken => 'Paste a valid AniList token.';

  @override
  String get errorTokenAuth => 'Couldn\'t authenticate this token.';

  @override
  String get errorInvalidAccount => 'Invalid AniList account.';

  @override
  String get errorSignInRequired =>
      'Sign in with your AniList account to continue.';

  @override
  String get errorAuthBrowser => 'Couldn\'t open the browser to sign in.';

  @override
  String get errorAuthInvalidResponse =>
      'Invalid authentication response from AniList.';

  @override
  String errorAuthDenied(String reason) {
    return 'Sign-in cancelled or denied: $reason';
  }

  @override
  String get errorSaveEntry => 'Couldn\'t save the entry to AniList.';

  @override
  String get errorEntryChanged =>
      'This title has changed on your list. Check what it has now, then save again.';

  @override
  String get errorRemoveEntry => 'Couldn\'t remove this title.';

  @override
  String get errorMediaNotFound => 'Title not found on AniList.';

  @override
  String get errorRequestFailed =>
      'Unexpected failure while contacting AniList.';

  @override
  String errorUserNotFound(String username) {
    return 'User \"$username\" not found.';
  }

  @override
  String get errorFollow => 'Couldn\'t update follow.';

  @override
  String get errorStatusEmpty => 'Write something before posting.';

  @override
  String errorStatusTooShort(String min) {
    return 'The status needs at least $min characters.';
  }

  @override
  String get errorStatusPost => 'Couldn\'t post the status.';

  @override
  String get errorDeleteActivity => 'Couldn\'t delete the activity.';

  @override
  String get errorLikeActivity => 'Couldn\'t like the activity.';

  @override
  String get errorSubscribe => 'Couldn\'t update the activity subscription.';

  @override
  String get errorReplyEmpty => 'Type a comment before sending.';

  @override
  String get errorReplyPost => 'Couldn\'t post the comment.';

  @override
  String get errorDeleteReply => 'Couldn\'t delete the comment.';

  @override
  String get errorLikeReply => 'Couldn\'t like the comment.';

  @override
  String get errorCharacterNotFound => 'Character not found.';

  @override
  String get errorStaffNotFound => 'Person not found.';

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';

  @override
  String get malErrorEmptyXml => 'Empty XML file.';

  @override
  String get malErrorGzip => 'Couldn\'t decompress the .xml.gz file.';

  @override
  String get malErrorInvalidXml =>
      'Invalid XML file. Pick an official MyAnimeList export.';

  @override
  String get malErrorUnrecognizedXml =>
      'XML format not recognized as a MyAnimeList export.';

  @override
  String get malErrorNoXmlEntries =>
      'No anime or manga entries found in the XML file.';

  @override
  String get malErrorOffline =>
      'No internet connection while reaching MyAnimeList.';

  @override
  String get malErrorTimeout => 'MyAnimeList took too long to respond.';

  @override
  String get malErrorPrivateOrNotFound =>
      'Private list or user not found on MyAnimeList.';

  @override
  String get malErrorPrivateList => 'Private or invalid list on MyAnimeList.';

  @override
  String get malErrorProfileNotFound => 'Profile not found on MyAnimeList.';

  @override
  String get malErrorRateLimited =>
      'MyAnimeList rate limit reached. Try again in a moment.';

  @override
  String malErrorHttp(int status) {
    return 'HTTP error $status while fetching the MyAnimeList list.';
  }

  @override
  String get malErrorUnexpectedResponse =>
      'Unexpected response from MyAnimeList.';

  @override
  String get malErrorFavoritesUnavailable =>
      'Favorites unavailable or profile not found.';

  @override
  String malErrorFavoritesHttp(int status) {
    return 'Couldn\'t load MyAnimeList favorites (HTTP $status).';
  }

  @override
  String get malErrorInvalidUsername =>
      'Enter a valid MyAnimeList user or link.';

  @override
  String malErrorNothingAccessible(String username) {
    return 'Couldn\'t access the lists or favorites of \"$username\".';
  }

  @override
  String get malErrorNothingSelected => 'Select at least one item to import.';

  @override
  String get mediaTypeAnime => 'Anime';

  @override
  String get mediaTypeManga => 'Manga';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get seasonSpring => 'Spring';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonFall => 'Fall';

  @override
  String get airingNow => 'Out now';

  @override
  String get roleMain => 'Main';

  @override
  String get roleSupporting => 'Supporting';

  @override
  String get roleBackground => 'Background';

  @override
  String get relationSequel => 'Sequel';

  @override
  String get relationPrequel => 'Prequel';

  @override
  String get relationAdaptation => 'Adaptation';

  @override
  String get relationSource => 'Source';

  @override
  String get relationSideStory => 'Side Story';

  @override
  String get relationSpinOff => 'Spin-off';

  @override
  String get relationAlternative => 'Alternative';

  @override
  String get relationParent => 'Parent';

  @override
  String get relationSummary => 'Summary';

  @override
  String get relationCharacter => 'Character';

  @override
  String get relationOther => 'Other';

  @override
  String get relationCompilation => 'Compilation';

  @override
  String get relationContains => 'Contains';

  @override
  String get unitEpisodeShort => 'ep';

  @override
  String get unitChapterShort => 'ch';

  @override
  String get noSynopsis => 'No synopsis available.';

  @override
  String get formatTvShort => 'TV Short';

  @override
  String get formatMovie => 'Movie';

  @override
  String get formatSpecial => 'Special';

  @override
  String get formatMusic => 'Music';

  @override
  String get formatNovel => 'Light Novel';

  @override
  String get formatOneShot => 'One-shot';

  @override
  String get sourceOriginal => 'Original';

  @override
  String get sourceWebNovel => 'Web Novel';

  @override
  String get sourceVisualNovel => 'Visual Novel';

  @override
  String get sourceGame => 'Game';

  @override
  String get sourceNovel => 'Novel';

  @override
  String get sourceComic => 'Comic';

  @override
  String get sourceDoujinshi => 'Doujinshi';

  @override
  String get sourceLiveAction => 'Live Action';

  @override
  String get sourceMultimedia => 'Multimedia';

  @override
  String get sourcePictureBook => 'Picture Book';

  @override
  String get sourceGameVn => 'Game / VN';

  @override
  String get otherPlural => 'Other';

  @override
  String get mediaStatusFinished => 'Finished';

  @override
  String get mediaStatusReleasing => 'Releasing';

  @override
  String get mediaStatusNotYetReleased => 'Not Yet Released';

  @override
  String get mediaStatusCancelled => 'Cancelled';

  @override
  String get mediaStatusHiatus => 'On Hiatus';

  @override
  String get unknown => 'Unknown';

  @override
  String get listStatusWatching => 'Watching';

  @override
  String get listStatusReading => 'Reading';

  @override
  String get listStatusPlanning => 'Planning';

  @override
  String get listStatusCompleted => 'Completed';

  @override
  String get listStatusPaused => 'Paused';

  @override
  String get listStatusDropped => 'Dropped';

  @override
  String get listStatusRewatching => 'Rewatching';

  @override
  String get listStatusRereading => 'Rereading';

  @override
  String get sortRecommended => 'Recommended';

  @override
  String get sortCompletion => 'Finished on';

  @override
  String get sortRemaining => 'Remaining';

  @override
  String get onThisDeviceHeader => 'ON THIS DEVICE';

  @override
  String get aniListAccountHeader => 'YOUR ANILIST ACCOUNT';

  @override
  String get dataHeader => 'DATA';

  @override
  String get aboutHeader => 'ABOUT';

  @override
  String get orderHeader => 'ORDER';

  @override
  String get appLanguage => 'App language';

  @override
  String get defaultOrderAppValue => 'App default';

  @override
  String get defaultOrderCustomValue => 'Custom';

  @override
  String get scoresHeader => 'SCORES';

  @override
  String get scoringSystem => 'Scoring system';

  @override
  String get scoreFormat100 => '100 points (75/100)';

  @override
  String get scoreFormat10Decimal => '10 points, decimal (7.5/10)';

  @override
  String get scoreFormat10 => '10 points (7/10)';

  @override
  String get scoreFormat5 => '5 stars';

  @override
  String get scoreFormat3 => '3 smileys';

  @override
  String get savedInAniListNote =>
      'Saved in your account; it also applies on the AniList site.';

  @override
  String get animeMangaSettings => 'Anime & manga';

  @override
  String get titlesHeader => 'TITLES';

  @override
  String get titleLanguage => 'Title language';

  @override
  String get titleLanguageRomaji => 'Romaji (Shingeki no Kyojin)';

  @override
  String get titleLanguageEnglish => 'English (Attack on Titan)';

  @override
  String get titleLanguageNative => 'Native (進撃の巨人)';

  @override
  String get staffNames => 'Names of people';

  @override
  String get staffNameRomajiWestern => 'Given name first (Eren Yeager)';

  @override
  String get staffNameRomaji => 'Family name first (Yeager Eren)';

  @override
  String get staffNameNative => 'Native (エレン・イェーガー)';

  @override
  String get contentHeader => 'CONTENT';

  @override
  String get adultContent => 'Adult content';

  @override
  String get adultContentSubtitle =>
      'Shows 18+ titles across the app. Your own lists always include them';

  @override
  String get advancedScoring => 'Advanced scoring';

  @override
  String get advancedScoringSubtitle =>
      'A score per category; the overall one is their average';

  @override
  String get advancedScoringUnsupported =>
      'Not available with stars or smileys';

  @override
  String get scoringCategories => 'Categories';

  @override
  String get addCategory => 'Add category';

  @override
  String get categoryName => 'Category name';

  @override
  String removeCategory(String name) {
    return 'Remove $name';
  }

  @override
  String get scoreByCategory => 'SCORE BY CATEGORY';

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get savedOnDeviceNote => 'Saved on this device.';

  @override
  String get appearanceSubtitle => 'Scores, list, bottom bar';

  @override
  String get notificationsSubtitle => 'Episodes, seasons, social';

  @override
  String get listsSubtitle => 'Scoring system, order';

  @override
  String get animeMangaSubtitle => 'Title language, names, etc.';

  @override
  String get listsSettings => 'Lists';

  @override
  String get defaultOrder => 'Default order';

  @override
  String get sortUpdated => 'Updated';

  @override
  String get sortYourScore => 'Your score';

  @override
  String get sortScore => 'Score';

  @override
  String get sortAniListScore => 'AniList score';

  @override
  String get sortTitle => 'Title';

  @override
  String get filterAll => 'All';

  @override
  String get filterNewEpisodes => 'New episode';

  @override
  String get filterReleasing => 'Releasing';

  @override
  String get filterFinished => 'Finished';

  @override
  String get filterNotYetReleased => 'Coming soon';

  @override
  String get filterHiatus => 'On hiatus';

  @override
  String get viewModeDetailed => 'Detailed';

  @override
  String get viewModeCompact => 'Compact';

  @override
  String get viewModeGrid => 'Grid';

  @override
  String get scoreStyleMinimal => 'Minimal';

  @override
  String get scoreStyleCompact => 'Compact';

  @override
  String get scoreStyleRank => 'Rank';

  @override
  String get notifCategoryAll => 'All';

  @override
  String get notifCategoryActivity => 'Activity';

  @override
  String get notifCategoryAiring => 'Episodes';

  @override
  String get notifCategoryFollows => 'Followers';

  @override
  String get notifCategoryMedia => 'Catalog';

  @override
  String get duoFilterBothWatching => 'Watching together';

  @override
  String get duoFilterBothCompleted => 'Completed together';

  @override
  String get duoSortAgreement => 'Most agreement';

  @override
  String get duoSortDisagreement => 'Most disagreement';

  @override
  String get duoSortFriendScore => 'Friend\'s score';

  @override
  String get duoFilterCompleted => 'Completed';

  @override
  String get duoFilterHighScore => 'Score ≥ 8';

  @override
  String get duoFilterCurrent => 'In progress';

  @override
  String get duoSortTopScore => 'Top score';

  @override
  String duoConfidenceHigh(int count) {
    return 'High confidence ($count scores in common)';
  }

  @override
  String duoConfidenceMedium(int count) {
    return 'Medium confidence ($count scores in common)';
  }

  @override
  String get duoConfidenceLowOne => 'Early estimate (1 score in common)';

  @override
  String duoConfidenceLow(int count) {
    return 'Early estimate ($count scores in common)';
  }

  @override
  String activityWatchedEp(String range) {
    return 'Watched ep. $range of ';
  }

  @override
  String activityWatchedEps(String range) {
    return 'Watched eps. $range of ';
  }

  @override
  String get activityWatched => 'Watched ';

  @override
  String activityReadCh(String range) {
    return 'Read ch. $range of ';
  }

  @override
  String activityReadChs(String range) {
    return 'Read chs. $range of ';
  }

  @override
  String get activityRead => 'Read ';

  @override
  String get activityCompleted => 'Completed ';

  @override
  String get activityPlansToRead => 'Plans to read ';

  @override
  String get activityPlansToWatch => 'Plans to watch ';

  @override
  String get activityDropped => 'Dropped ';

  @override
  String get activityPaused => 'Paused ';

  @override
  String youAndFriend(String name) {
    return 'You and $name';
  }

  @override
  String get notStartedYet => 'About to start';

  @override
  String youAndCount(int count) {
    return 'You and $count others';
  }

  @override
  String friendsCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString friends',
      one: '1 friend',
    );
    return '$_temp0';
  }

  @override
  String get feedFilterAll => 'All';

  @override
  String get feedFilterLists => 'Lists';

  @override
  String get feedFilterPosts => 'Posts';

  @override
  String notifEpisodeOf(int episode) {
    return 'Episode $episode of ';
  }

  @override
  String get notifNewEpisodeOf => 'New episode of ';

  @override
  String get notifAired => ' has aired.';

  @override
  String get notifFollowing => ' started following you.';

  @override
  String get notifFollowRequest => ' sent you a follow request.';

  @override
  String get notifFollowAccepted => ' accepted your follow request.';

  @override
  String get notifActivityReply => ' replied to your activity.';

  @override
  String get notifActivityReplySubscribed =>
      ' replied to an activity you follow.';

  @override
  String get notifActivityLike => ' liked your activity.';

  @override
  String get notifActivityReplyLike => ' liked your comment.';

  @override
  String get notifActivityMention => ' mentioned you in an activity.';

  @override
  String get notifActivityMessage => ' sent a message to your profile.';

  @override
  String get notifThreadMention => ' mentioned you in the forum.';

  @override
  String get notifThreadReply => ' replied to you in the forum.';

  @override
  String get notifThreadSubscribed => ' commented on a thread you follow.';

  @override
  String get notifThreadCommentLike => ' liked your forum comment.';

  @override
  String get notifThreadLike => ' liked your forum thread.';

  @override
  String get notifRelatedAdded => ' was added as a related title.';

  @override
  String get notifDataChanged => ' had its data updated on AniList.';

  @override
  String get notifMerged => ' was merged in the catalog.';

  @override
  String get notifDeleted => ' was removed from the AniList catalog.';

  @override
  String get notifGeneric => ' sent a notification.';

  @override
  String get sortTrending => 'Trending';

  @override
  String get sortPopularity => 'Most Popular';

  @override
  String get sortTopScore => 'Top Score';

  @override
  String get sortNewest => 'Newest';

  @override
  String get oneActiveDayHint => '1 active day • tap a day';

  @override
  String activeDaysHint(int count) {
    return '$count active days • tap a day';
  }

  @override
  String get oneTitleIn => '1 title in ';

  @override
  String titlesIn(int count) {
    return '$count titles in ';
  }

  @override
  String episodesShortValue(String value) {
    return '$value eps';
  }

  @override
  String chaptersShortValue(String value) {
    return '$value ch.';
  }

  @override
  String get malStepQueryingMal => 'Querying MyAnimeList...';

  @override
  String malStepFetchingAnimeList(String username) {
    return 'Fetching $username\'s anime list...';
  }

  @override
  String malStepFetchingMangaList(String username) {
    return 'Fetching $username\'s manga list...';
  }

  @override
  String malStepFetchingAnimeCount(int count) {
    return 'Fetching anime ($count loaded)...';
  }

  @override
  String malStepFetchingMangaCount(int count) {
    return 'Fetching manga ($count loaded)...';
  }

  @override
  String malStepFetchingFavorites(String username) {
    return 'Fetching $username\'s favorites...';
  }

  @override
  String get malStepMatchingFavorites => 'Matching favorites on AniList...';

  @override
  String get malStepStarting => 'Starting import...';

  @override
  String get malStepCheckingAnime => 'Checking your current anime list...';

  @override
  String get malStepCheckingManga => 'Checking your current manga list...';

  @override
  String malStepWaitingRateLimit(int seconds) {
    return 'Waiting for AniList rate limit (${seconds}s)...';
  }

  @override
  String malStepMappingAnime(int count) {
    return 'Mapping $count anime IDs...';
  }

  @override
  String malStepMappingManga(int count) {
    return 'Mapping $count manga IDs...';
  }

  @override
  String get malStepImportingAnime => 'Importing anime...';

  @override
  String get malStepImportingManga => 'Importing manga...';

  @override
  String malStepImportingAnimeCount(int count, int total) {
    return 'Importing anime ($count/$total)...';
  }

  @override
  String malStepImportingMangaCount(int count, int total) {
    return 'Importing manga ($count/$total)...';
  }

  @override
  String malStepImportingFavoritesCount(int count, int total) {
    return 'Importing favorites ($count/$total)...';
  }

  @override
  String zeroToMax(int max) {
    return '0 to $max';
  }

  @override
  String get followerSingular => 'follower';

  @override
  String get followersPlural => 'followers';

  @override
  String get followingLower => 'following';

  @override
  String get detailsSectionHeader => 'DETAILS';

  @override
  String get socialSectionHeader => 'SOCIAL';

  @override
  String get signingInTitle => 'Linking your account';

  @override
  String get signingInMessage => 'Getting your profile and lists from AniList.';

  @override
  String get goToExplore => 'Go to Explore';

  @override
  String nextEpisodeIn(int episode, String countdown) {
    return 'Ep $episode in $countdown';
  }

  @override
  String nextEpisodeInDays(int days, int episode) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ep $episode in $days days',
      one: 'Ep $episode in 1 day',
    );
    return '$_temp0';
  }

  @override
  String episodesToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes to watch',
      one: '1 episode to watch',
    );
    return '$_temp0';
  }

  @override
  String chaptersToRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters to read',
      one: '1 chapter to read',
    );
    return '$_temp0';
  }

  @override
  String episodeReached(int number) {
    return 'Ep. $number';
  }

  @override
  String chapterReached(int number) {
    return 'Ch. $number';
  }

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português (Brasil)';

  @override
  String get languageSpanish => 'Español';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String get removeRecentSearch => 'Remove from history';

  @override
  String seeAllResultsFor(String query) {
    return 'See all results for \"$query\"';
  }

  @override
  String get noSuggestionsHint =>
      'No suggestions yet: AniList matches whole words, so finish the word or see all results.';

  @override
  String get suggestionsPausedHint =>
      'Suggestions are paused for a moment, to spare AniList\'s request limit. See all results to search now.';

  @override
  String addedToList(String title, String status) {
    return '$title added to $status.';
  }

  @override
  String get episodeAlertsChannel => 'New episodes';

  @override
  String get episodeAlertsChannelDescription =>
      'When an episode of an anime you\'re watching airs.';

  @override
  String episodeAlertBody(int episode) {
    return 'Episode $episode is out';
  }

  @override
  String get activityAlertsChannel => 'AniList activity';

  @override
  String get activityAlertsChannelDescription =>
      'Replies, likes, mentions, follows and new releases from your AniList account.';

  @override
  String get phoneNotificationsBlocked =>
      'Notifications are off for AniX on this phone, so none of these reach it.';

  @override
  String get phoneNotificationsAllow => 'Allow';

  @override
  String get phoneNotificationsBattery =>
      'Android may hold or drop these alerts to save battery. Let AniX run in the background so they always arrive.';

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateVersion(String version) {
    return 'Version $version';
  }

  @override
  String updateVersionWithSize(String version, String sizeMb) {
    return 'Version $version · $sizeMb MB';
  }

  @override
  String updateDownloading(int percent) {
    return 'Downloading… $percent%';
  }

  @override
  String get updateLater => 'Later';

  @override
  String get updateNow => 'Update';

  @override
  String get updateErrorDownload =>
      'Couldn\'t download the update. Try again in a moment.';

  @override
  String get updateErrorCorrupt => 'The download came out damaged. Try again.';

  @override
  String get copyText => 'Copy text';

  @override
  String get textCopied => 'Text copied';

  @override
  String get moreOptions => 'More options';

  @override
  String get season => 'Season';

  @override
  String get anySeason => 'Any season';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get startDate => 'Start date';

  @override
  String get endDate => 'End date';

  @override
  String get clearDate => 'Clear date';

  @override
  String get sortOrder => 'Order';

  @override
  String get sortLatest => 'Latest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortBestFirst => 'Best first';

  @override
  String get sortBestLast => 'Best last';

  @override
  String get sortHighest => 'Highest';

  @override
  String get sortLowest => 'Lowest';

  @override
  String get sortMost => 'Most';

  @override
  String get sortFewest => 'Fewest';

  @override
  String get sortAToZ => 'A to Z';

  @override
  String get sortZToA => 'Z to A';

  @override
  String get sortNextEpisode => 'Next episode';

  @override
  String get sortLength => 'Length';

  @override
  String get sortAdded => 'Added';

  @override
  String get sortReleaseDate => 'Release date';

  @override
  String get sortByPopularity => 'Popularity';

  @override
  String get sortFinishDate => 'Finish date';

  @override
  String get sortAniListScoreShort => 'AniList score';

  @override
  String get sortSooner => 'Sooner';

  @override
  String get sortLater => 'Later';

  @override
  String get sortShortest => 'Shortest';

  @override
  String get sortLongest => 'Longest';

  @override
  String get sortLeast => 'Least';

  @override
  String get pickInclude => 'Include';

  @override
  String get pickExclude => 'Exclude';

  @override
  String pickedOut(String name) {
    return 'No $name';
  }

  @override
  String get pickModeHint => 'What a tap does';

  @override
  String get listEndMessage => 'You\'ve reached the end';

  @override
  String milestoneAnimeCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString anime completed!';
  }

  @override
  String milestoneMangaCompleted(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString manga completed!';
  }

  @override
  String milestoneEpisodesWatched(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString episodes watched!';
  }

  @override
  String milestoneChaptersRead(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString chapters read!';
  }

  @override
  String get editProfileImagesTitle => 'Avatar and banner';

  @override
  String get editProfileImagesBody =>
      'AniList only lets you change these images on its website. Save them there, then come back: your profile refreshes on its own.';

  @override
  String get editProfileImagesAction => 'Open AniList settings';

  @override
  String get activityThisWeek => 'This week';

  @override
  String get activityLastWeek => 'Last week';

  @override
  String get activityEarlier => 'Earlier';

  @override
  String activityUpdatesCount(int count) {
    return '$count updates';
  }

  @override
  String get duoSameScore => 'Same score';

  @override
  String duoScoresApart(String gap) {
    return 'Apart by $gap';
  }

  @override
  String duoScoreGap(String gap) {
    return '$gap apart';
  }

  @override
  String duoYouAnd(String name) {
    return 'You and $name';
  }

  @override
  String get duoAffinityLabel => 'affinity';

  @override
  String get duoHowCalculated => 'How it’s calculated';

  @override
  String get duoHoldToSave => 'hold one to save it';

  @override
  String notifEpisodeRange(int first, int last) {
    return 'Episodes $first to $last';
  }

  @override
  String notifEpisodeCount(int count) {
    return '$count episodes';
  }

  @override
  String get notifEpisodesOfJoin => ' of ';

  @override
  String get notifAiredMany => ' aired.';

  @override
  String notifCount(int count) {
    return '$count notifications';
  }

  @override
  String get notifUnread => 'Unread';

  @override
  String notifEpisodeNumber(int episode) {
    return 'Episode $episode';
  }

  @override
  String calendarEpisodeIn(int episode, String time) {
    return 'Ep. $episode · in $time';
  }

  @override
  String calendarEpisodeAired(int episode) {
    return 'Ep. $episode · out now';
  }

  @override
  String get calendarOnMyList => 'On my list';

  @override
  String get statsMostWatched => 'What you watch most';

  @override
  String get statsMostRead => 'What you read most';

  @override
  String get statsMostSeenOther => 'Most common';

  @override
  String get statsYouVsMost => 'You vs. most people';

  @override
  String statsNameVsMost(String name) {
    return '$name vs. most people';
  }

  @override
  String get statsLikedMore => 'Liked more';

  @override
  String get statsLikedLess => 'Liked less';

  @override
  String get statsStudios => 'Studios';

  @override
  String get statsSource => 'Source';

  @override
  String get statsLegendWatched => 'How much you watch';

  @override
  String get statsLegendRead => 'How much you read';

  @override
  String get statsLegendLiked => 'How much you like it';

  @override
  String get statsShareOfTotal => 'Share of the total';

  @override
  String get statsBubbleSize => 'Size: titles';

  @override
  String get statsHighestMean => 'Highest mean score';

  @override
  String get statsLowestMean => 'Lowest mean score';

  @override
  String statsRankByTitles(int rank) {
    return 'No. $rank by titles';
  }

  @override
  String get duoTasteTitle => 'Your tastes';

  @override
  String get duoTasteCaption => '% of each one\'s list';

  @override
  String get duoTasteSimilar => 'Similar here';

  @override
  String get duoTasteMoreYours => 'More present in your list';

  @override
  String duoTasteMoreTheirs(String name) {
    return 'More present in $name\'s list';
  }

  @override
  String get duoSideBySide => 'Side by side';

  @override
  String get duoHoursWatched => 'Hours watched';

  @override
  String get duoEpisodes => 'Episodes';

  @override
  String get duoVolumes => 'Volumes';

  @override
  String get duoTitles => 'Titles';

  @override
  String get duoScoresTitle => 'How you score';

  @override
  String get duoScoresCaption => '% of each one\'s scores';

  @override
  String duoScoreName(int score) {
    return 'Score $score';
  }

  @override
  String duoYouStricter(String mine, String name, String theirs) {
    return 'You\'re the stricter one: your mean is $mine, $name\'s is $theirs';
  }

  @override
  String duoNameStricter(String name, String theirs, String mine) {
    return '$name is the stricter one: mean $theirs, yours is $mine';
  }

  @override
  String duoSimilarStrictness(String mine, String name, String theirs) {
    return 'About equally strict: your mean is $mine, $name\'s is $theirs';
  }

  @override
  String get duoDisagreeTitle => 'Where you disagree';

  @override
  String get duoYouLikedMore => 'You liked it more';

  @override
  String duoNameLikedMore(String name) {
    return '$name liked it more';
  }

  @override
  String statsShareOfList(int percent) {
    return '$percent% of the list';
  }

  @override
  String statsShareOfScores(int percent) {
    return '$percent% of the scores';
  }

  @override
  String get statsPeakYear => 'The year with the most titles';

  @override
  String get statsHoursLower => 'hours';

  @override
  String get seeAll => 'See all';

  @override
  String get statsHours => 'Hours';

  @override
  String timeAgoDaysRange(int from, int to) {
    return '$from–${to}d ago';
  }

  @override
  String timeAgoHoursRange(int from, int to) {
    return '$from–${to}h ago';
  }

  @override
  String feedDeckAnimeCount(int count) {
    return '$count anime';
  }

  @override
  String feedDeckMangaCount(int count) {
    return '$count manga';
  }

  @override
  String feedDeckTitleCount(int count) {
    return '$count titles';
  }

  @override
  String feedDeckTitles(String first, String second, int count) {
    return '$first, $second and $count more';
  }

  @override
  String get feedTabAll => 'All';

  @override
  String get feedTabFriends => 'Friends';

  @override
  String get feedDeckWatched => 'Watched episodes of ';

  @override
  String get feedDeckRead => 'Read chapters of ';

  @override
  String get giveScore => 'Rate';

  @override
  String countToWatch(int count) {
    return '$count to watch';
  }

  @override
  String rewatchedTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rewatched $count times',
      one: 'rewatched once',
    );
    return '$_temp0';
  }

  @override
  String rereadTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'reread $count times',
      one: 'reread once',
    );
    return '$_temp0';
  }

  @override
  String get markNextEpisode => 'Mark the next episode as watched';

  @override
  String get markNextChapter => 'Mark the next chapter as read';

  @override
  String get viewModeSection => 'Layout';

  @override
  String get pickTapHint => 'Tap to include, again to hide';

  @override
  String get searchTagsHint => 'Search tags';

  @override
  String get loadingTags => 'Loading…';

  @override
  String get searchGenresHint => 'Search genres';

  @override
  String withoutGenre(String genre) {
    return 'without $genre';
  }

  @override
  String get yearSingle => 'One year';

  @override
  String get yearSince => 'Since';

  @override
  String get yearBetween => 'Between';

  @override
  String get postingRulesTitle => 'Before you post';

  @override
  String get postingRulesMessage =>
      'What you write goes to AniList and anyone can see it. No harassment, hate, threats, sexual content, spam or anything illegal.';

  @override
  String get acceptTerms => 'Accept the terms and continue';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get contactDeveloper => 'Contact';

  @override
  String get malExportHint =>
      'Export your list on MyAnimeList (Settings > Export) and pick the file here.';

  @override
  String get duoShare => 'Share comparison';

  @override
  String get duoCardStyleSuri => 'With Suri';

  @override
  String get duoCardStyleFaces => 'Photos';

  @override
  String get duoCardStyleCover => 'Cover';

  @override
  String get duoCardStyleScoreboard => 'Scoreboard';

  @override
  String get shareImage => 'Share image';

  @override
  String get shareImageFailed => 'Couldn\'t share the image. Try again.';

  @override
  String duoCardImageLabel(String me, String friend, int percent) {
    return '$me and $friend: $percent% affinity';
  }

  @override
  String duoCardNames(String me, String friend) {
    return '$me and $friend';
  }

  @override
  String duoCardInCommon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles in common',
      one: '1 title in common',
    );
    return '$_temp0';
  }

  @override
  String get duoCardAffinity => 'Affinity';

  @override
  String get duoTierSoulmates => 'Soulmates';

  @override
  String get duoTierNearlySame => 'Nearly the same taste';

  @override
  String get duoTierGoodMatch => 'A good match';

  @override
  String get duoTierHalfway => 'Half and half';

  @override
  String get duoTierApartAnime => 'To each their own anime';

  @override
  String get duoTierApartManga => 'To each their own manga';

  @override
  String get duoCardLoved => 'Both love';

  @override
  String get duoCardAgreed => 'At least they agree on this';

  @override
  String get duoCardShared => 'On both lists';

  @override
  String duoCardSameScore(String score) {
    return 'Both gave it $score';
  }

  @override
  String duoCardScores(String mine, String friend) {
    return 'Scores: $mine and $friend';
  }

  @override
  String get duoCardFight => 'Fighting words';

  @override
  String duoCardGave(String me, String mine, String friend, String theirs) {
    return '$me gave $mine, $friend gave $theirs';
  }

  @override
  String get duoCardNoFight => 'No score to fight over';

  @override
  String get duoCardTagline => 'AniList comparison';

  @override
  String yearCardOpen(String year) {
    return 'Your $year in pictures';
  }

  @override
  String get yearCardOpenHint => 'See and share what you finished';

  @override
  String get yearCardStylePoster => 'Poster';

  @override
  String get yearCardStylePodium => 'Podium';

  @override
  String get yearCardStyleMonths => 'Months';

  @override
  String get yearCardStyleNumbers => 'Numbers';

  @override
  String yearCardMine(String year) {
    return 'My $year';
  }

  @override
  String yearCardPodium(String year) {
    return 'My $year\npodium';
  }

  @override
  String yearCardCovers(String year) {
    return '$year in covers';
  }

  @override
  String yearCardOf(String name, String year) {
    return '$name\'s $year';
  }

  @override
  String yearCardFinished(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'titles finished',
      one: 'title finished',
    );
    return '$_temp0';
  }

  @override
  String yearCardTitles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'titles',
      one: 'title',
    );
    return '$_temp0';
  }

  @override
  String get yearCardOfAnime => 'of anime';

  @override
  String yearCardHoursOfAnime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours of anime',
      one: 'hour of anime',
    );
    return '$_temp0';
  }

  @override
  String yearCardChapters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'chapters',
      one: 'chapter',
    );
    return '$_temp0';
  }

  @override
  String yearCardInMonth(String month) {
    return 'in $month';
  }

  @override
  String yearCardAboutDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'about $count days',
      one: 'about a whole day',
    );
    return '$_temp0';
  }

  @override
  String yearCardAnimeAndManga(int anime, int manga) {
    return '$anime anime, $manga manga';
  }

  @override
  String get yearCardOnlyAnime => 'all of them anime';

  @override
  String get yearCardOnlyManga => 'all of them manga';

  @override
  String get yearCardFavorite => 'Favorite of the year';

  @override
  String get yearCardHighlight => 'One of the year';

  @override
  String yearCardScore(String score) {
    return 'Score: $score';
  }

  @override
  String yearCardGenre(String genre) {
    return 'Genre of the year: $genre';
  }

  @override
  String yearCardBusiest(String month) {
    return 'Busiest month: $month';
  }

  @override
  String yearCardMoreChapters(String count) {
    return '$count chapters read too';
  }

  @override
  String yearCardNext(String year) {
    return 'Here\'s to $year';
  }

  @override
  String yearCardImageLabel(String name, int count, String year) {
    return '$name: $count titles finished in $year';
  }

  @override
  String get yearCardShowSuri => 'Show Suri';

  @override
  String seriesSeasons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seasons',
      one: '1 season',
    );
    return '$_temp0';
  }

  @override
  String seriesEpisodes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes',
      one: '1 episode',
    );
    return '$_temp0';
  }

  @override
  String seriesSeason(int number) {
    return 'Season $number';
  }

  @override
  String seriesSeasonPart(int number, int part) {
    return 'Season $number, part $part';
  }

  @override
  String get seriesFavorite => 'Your top pick';

  @override
  String seriesYears(int from, int to) {
    return '$from to $to';
  }

  @override
  String mediaYourScore(String score) {
    return 'Your score $score';
  }

  @override
  String get mediaNotStarted => 'Not started yet';

  @override
  String get mediaWatchedAll => 'You\'ve watched it all';

  @override
  String get mediaReadAll => 'You\'ve read it all';

  @override
  String mediaFinishedOn(String date) {
    return 'Finished on $date';
  }

  @override
  String premieresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Premieres in $count days',
      one: 'Premieres tomorrow',
      zero: 'Premieres today',
    );
    return '$_temp0';
  }

  @override
  String episodesUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'episodes',
      one: 'episode',
    );
    return '$_temp0';
  }

  @override
  String get mediaAdd => 'Add';

  @override
  String get mediaWantToWatch => 'Want to watch';

  @override
  String get mediaWantToRead => 'Want to read';

  @override
  String get mediaRewatch => 'Rewatch';

  @override
  String get mediaReread => 'Reread';

  @override
  String get mediaStudio => 'Studio';

  @override
  String get entryEditAll => 'Edit everything';

  @override
  String get entryEditAllHint => 'Dates, notes, privacy and removing it';

  @override
  String get entryRemoveScore => 'Remove score';

  @override
  String get seriesNotOnList => 'Not on your list';

  @override
  String get seriesPlan => 'Plan';

  @override
  String get seriesExtras => 'More of this series';

  @override
  String get reviews => 'Reviews';

  @override
  String reviewLikes(int likes, int total) {
    return '$likes of $total liked it';
  }

  @override
  String get reviewSpoiler => 'Spoiler, tap to show';

  @override
  String get reviewImage => 'Open image';

  @override
  String get reviewVideo => 'Open video';

  @override
  String get reviewSortMostLiked => 'Most liked';

  @override
  String get reviewSortNewest => 'Newest';

  @override
  String get reviewQuestion => 'Did you like this review?';

  @override
  String get reviewLike => 'I liked it';

  @override
  String get reviewDislike => 'I didn\'t like it';

  @override
  String get signInToVote =>
      'Sign in with your AniList account to vote on reviews.';

  @override
  String get reviewsLoadError => 'Could not load the reviews';

  @override
  String get reviewLoadError => 'Could not load the review';

  @override
  String get reviewsEmptyTitle => 'No reviews yet';

  @override
  String get reviewsEmptyMessage =>
      'Nobody has reviewed this title on AniList.';

  @override
  String get discussions => 'Discussions';

  @override
  String get discussion => 'Discussion';

  @override
  String get threadSortRecent => 'Latest replies';

  @override
  String get threadSortMostReplied => 'Most discussed';

  @override
  String threadLastReply(String when) {
    return 'Last comment $when';
  }

  @override
  String get threadsLoadError => 'Could not load the discussions';

  @override
  String get threadsEmptyTitle => 'No discussions yet';

  @override
  String get threadsEmptyMessage =>
      'Nobody has started a discussion about this title on AniList.';

  @override
  String get errorThreadNotFound => 'Discussion not found.';

  @override
  String get errorActivityNotFound =>
      'Activity not found. It may have been deleted.';

  @override
  String get activityLoadError => 'Could not load the activity';

  @override
  String get threadLoadError => 'Could not load the discussion';

  @override
  String get seeAllComments => 'See all comments';

  @override
  String get like => 'Like';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get signInToLike => 'Sign in with your AniList account to like posts.';

  @override
  String get comments => 'Comments';

  @override
  String get mediaGenresAndTags => 'Genres and tags';

  @override
  String get mediaTags => 'Tags';

  @override
  String get mediaTagSpoilersTitle => 'Spoilers';

  @override
  String mediaTagSpoilers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count spoilers',
      one: 'Show 1 spoiler',
    );
    return '$_temp0';
  }

  @override
  String get mediaRankings => 'Ranking';

  @override
  String get mediaRankingAllTime => 'All time';

  @override
  String get mediaHighestRated => 'Highest rated';

  @override
  String get mediaMostPopular => 'Most popular';

  @override
  String get mediaOnLists => 'On people\'s lists';

  @override
  String mediaPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'people',
      one: 'person',
    );
    return '$_temp0';
  }

  @override
  String get mediaPeopleHeader => 'People';

  @override
  String get mediaShare => 'Share';

  @override
  String mediaShareOfScores(String percent) {
    return '$percent of the scores';
  }

  @override
  String mediaShareOfLists(String percent) {
    return '$percent of the lists';
  }

  @override
  String get mediaStatsEmptyTitle => 'No stats yet';

  @override
  String get mediaStatsEmptyMessage =>
      'Nobody has this title on their list on AniList.';

  @override
  String mediaScoreName(String score) {
    return 'Score $score';
  }

  @override
  String get findPeopleAction => 'Find people';

  @override
  String get friendsSearchHint => 'Search people...';

  @override
  String get discoverPeople => 'Discover';

  @override
  String get pinFriends => 'Pin friends';

  @override
  String get pinFriendsTitle => 'Pick who stays in front';

  @override
  String get friendsPinned => 'Pinned';

  @override
  String get friendsPostedRecently => 'Posted recently';

  @override
  String get friendsAllByName => 'All, A to Z';

  @override
  String get friendsYours => 'Your friends';

  @override
  String get friendsOnAniList => 'On AniList';

  @override
  String get peopleLikeYou => 'People like you';

  @override
  String get peopleLikeYouHint => 'They follow the same titles as you';

  @override
  String get peopleLikeYouEmpty =>
      'No suggestions now. They come from the titles you are watching or reading.';

  @override
  String titlesInCommon(String titles) {
    return 'In common: $titles';
  }

  @override
  String watchingTitleLine(String title) {
    return 'Watching $title';
  }

  @override
  String readingTitleLine(String title) {
    return 'Reading $title';
  }

  @override
  String get mediaTabCast => 'Cast';

  @override
  String get mediaTabSocial => 'Social';

  @override
  String seeAllOf(String section) {
    return 'See all: $section';
  }

  @override
  String get voiceLanguage => 'Voice language';

  @override
  String get mediaStudios => 'Studio and producers';

  @override
  String get mediaAuthors => 'Authors';

  @override
  String get mediaInformation => 'More info';

  @override
  String get mediaEpisodes => 'Episodes';

  @override
  String get mediaVolumes => 'Volumes';

  @override
  String get mediaAired => 'Aired';

  @override
  String get mediaPublished => 'Published';

  @override
  String dateRangeOngoing(String start) {
    return '$start – now';
  }

  @override
  String get titleRomajiShort => 'Romaji';

  @override
  String get titleNativeShort => 'Native';

  @override
  String minutesEach(int count) {
    return '$count min';
  }

  @override
  String get trailer => 'Trailer';

  @override
  String get showAsTable => 'Show as a table';

  @override
  String get showAsChart => 'Show as a chart';

  @override
  String get castEmptyTitle => 'No cast yet';

  @override
  String get castEmptyMessage =>
      'AniList has no characters or staff for this title.';

  @override
  String threadEpisode(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Episodes',
      one: 'Episode',
    );
    return '$_temp0';
  }

  @override
  String threadChapter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Chapters',
      one: 'Chapter',
    );
    return '$_temp0';
  }

  @override
  String get forumTitle => 'Forum';

  @override
  String get forumSearchHint => 'Search the forum';

  @override
  String get forumShowNews => 'See new replies';

  @override
  String get forumEpisodes => 'Episodes of the week';

  @override
  String get forumConversations => 'Conversations';

  @override
  String forumLastReply(String when) {
    return 'Last reply $when';
  }

  @override
  String forumReplies(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString replies',
      one: '1 reply',
      zero: 'No replies',
    );
    return '$_temp0';
  }

  @override
  String get forumLoadError => 'Could not load the forum';

  @override
  String get forumNoMatchTitle => 'No discussion found';

  @override
  String get forumNoMatchMessage => 'Try other words or another category.';

  @override
  String get threadSortNewest => 'New discussions';

  @override
  String get followThread => 'Get notified of new comments';

  @override
  String get unfollowThread => 'Stop notifications of this discussion';

  @override
  String get threadFollowed => 'You\'ll be notified of new comments';

  @override
  String get threadUnfollowed => 'You won\'t be notified anymore';

  @override
  String get errorFollowThread =>
      'Couldn\'t change the notifications of this discussion.';

  @override
  String get forumResults => 'Results';

  @override
  String forumMoreReplies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'See $count more replies',
      one: 'See 1 more reply',
    );
    return '$_temp0';
  }

  @override
  String get forumFollowedEmptyTitle => 'You don\'t follow any discussion';

  @override
  String get forumFollowedEmptyMessage =>
      'Tap the bell in a discussion to be notified of new comments.';

  @override
  String get commentSortOldest => 'Oldest';

  @override
  String get commentSortNewest => 'Newest';

  @override
  String get threadOrder => 'Order';

  @override
  String get threadLocked => 'Locked: takes no new replies';

  @override
  String get forumCategoryAll => 'All';

  @override
  String get forumCategoryAnime => 'Anime';

  @override
  String get forumCategoryManga => 'Manga';

  @override
  String get forumCategoryReleases => 'Episodes and chapters';

  @override
  String get forumCategoryRecommendations => 'Recommendations';

  @override
  String get forumCategoryNews => 'News';

  @override
  String get forumCategoryGeneral => 'General';

  @override
  String get forumCategoryLightNovels => 'Light novels';

  @override
  String get forumCategoryVisualNovels => 'Visual novels';

  @override
  String get forumCategoryGaming => 'Gaming';

  @override
  String get forumCategoryMusic => 'Music';

  @override
  String get forumCategoryForumGames => 'Forum games';

  @override
  String get forumCategoryEvents => 'Events';

  @override
  String get forumCategoryApps => 'AniList apps';

  @override
  String get forumCategoryListCustomisation => 'List customisation';

  @override
  String get forumCategorySiteFeedback => 'Site feedback';

  @override
  String get forumCategoryBugReports => 'Bug reports';

  @override
  String get forumCategoryAnnouncements => 'Site announcements';

  @override
  String get reply => 'Reply';

  @override
  String get replyWriteHint => 'Write your reply';

  @override
  String get replySend => 'Send';

  @override
  String get replyPreview => 'Preview';

  @override
  String get replyKeepWriting => 'Edit';

  @override
  String get replyPosted => 'Reply posted on AniList!';

  @override
  String get signInToReply => 'Sign in with your AniList account to reply.';

  @override
  String get markBold => 'Bold';

  @override
  String get markItalic => 'Italic';

  @override
  String get markLink => 'Link';

  @override
  String get markSpoiler => 'Spoiler';

  @override
  String get aniXForumTitle => 'AniX forum';

  @override
  String get aniXForumLine => 'Help make the app better';

  @override
  String get aniXForumAsk => 'What\'s missing in AniX?';

  @override
  String get aniXWrite => 'Write';

  @override
  String get aniXSuggestions => 'Suggestions';

  @override
  String get aniXProblems => 'Problems';

  @override
  String get aniXQuestions => 'Questions';

  @override
  String get aniXCriticisms => 'Criticism';

  @override
  String get aniXOthers => 'Other topics';

  @override
  String get aniXSuggestion => 'Suggestion';

  @override
  String get aniXProblem => 'Problem';

  @override
  String get aniXQuestion => 'Question';

  @override
  String get aniXCriticism => 'Criticism';

  @override
  String get aniXOther => 'Something else';

  @override
  String get aniXSuggestionHint => 'Something new or different';

  @override
  String get aniXProblemHint => 'Something broken';

  @override
  String get aniXQuestionHint => 'How to do something';

  @override
  String get aniXCriticismHint => 'What isn\'t good';

  @override
  String get aniXSuggest => 'Suggest';

  @override
  String get aniXTellProblem => 'Report one';

  @override
  String get aniXAskQuestion => 'Ask';

  @override
  String get aniXCriticize => 'Criticize';

  @override
  String get aniXMostVotedFirst => 'Most voted first';

  @override
  String get aniXNewestFirst => 'Newest first';

  @override
  String get aniXLatest => 'What\'s new';

  @override
  String get aniXMine => 'Yours';

  @override
  String get aniXMineOnlyHere => 'Only this phone opens this list';

  @override
  String aniXMineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posts',
      one: '1 post',
      zero: 'Nothing yet',
    );
    return '$_temp0';
  }

  @override
  String aniXMineNews(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with news from AniX',
      one: '1 with news from AniX',
      zero: 'Nothing new',
    );
    return '$_temp0';
  }

  @override
  String get aniXMineEmptyTitle => 'Nothing of yours here';

  @override
  String get aniXMineEmptyMessage => 'What you write shows in this list.';

  @override
  String get aniXEmptyTitle => 'Nothing here yet';

  @override
  String get aniXEmptyMessage =>
      'Be the first to send an idea, a question or criticism.';

  @override
  String get aniXEmptyTeam => 'What you approve shows up here.';

  @override
  String get aniXProgressReceived => 'Received';

  @override
  String get aniXProgressPlanned => 'Planned';

  @override
  String get aniXProgressStarted => 'In progress';

  @override
  String get aniXProgressDone => 'Done';

  @override
  String get aniXProgressDeclined => 'Not planned';

  @override
  String get aniXProgressAnswered => 'Answered';

  @override
  String get aniXProblemReceived => 'Received';

  @override
  String get aniXProblemStarted => 'Being fixed';

  @override
  String get aniXProblemDone => 'Fixed';

  @override
  String get aniXProblemDeclined => 'Not planned';

  @override
  String get aniXWaiting => 'Waiting for approval';

  @override
  String get aniXRefused => 'Not published';

  @override
  String get aniXWaitingExplanation =>
      'For now only you see it. We\'ll let you know when everyone can.';

  @override
  String get aniXRefusedTitle => 'It wasn\'t published';

  @override
  String get aniXRefusalOffTopic => 'This place is only about the app.';

  @override
  String get aniXRefusalDuplicate => 'There is already one like it.';

  @override
  String get aniXRefusalOffensive => 'It has something offensive, or spam.';

  @override
  String get aniXRefusalOther => 'It does not fit here.';

  @override
  String get aniXTalk => 'Talk to AniX';

  @override
  String get aniXAnswered => 'AniX answered';

  @override
  String get aniXReceivedTitle => 'We got it';

  @override
  String get aniXReceivedMessage =>
      'AniX hasn\'t answered yet. It shows here when something changes.';

  @override
  String get aniXWantToo => 'Me too';

  @override
  String get aniXHappensToo => 'Happens to me too';

  @override
  String aniXPeopleToo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people too',
      one: '1 person too',
      zero: '',
    );
    return '$_temp0';
  }

  @override
  String get aniXReplies => 'Replies';

  @override
  String get aniXNoReplies => 'Nobody else has replied yet.';

  @override
  String get aniXPrivateTalk => 'Private conversation';

  @override
  String get aniXPrivateExplanation =>
      'Only you and AniX see this conversation';

  @override
  String get aniXMessage => 'Message';

  @override
  String get aniXAskType => 'What do you want to tell us?';

  @override
  String get aniXTitleHint => 'Title';

  @override
  String get aniXTextHint => 'Tell us more';

  @override
  String get aniXWhoSees => 'Who can see it?';

  @override
  String get aniXEveryone => 'Everyone';

  @override
  String get aniXEveryoneHint => 'Shows after it is approved';

  @override
  String get aniXOnlyAniX => 'Only AniX';

  @override
  String get aniXOnlyAniXHint => 'A private conversation';

  @override
  String get aniXSentTitle => 'We got it!';

  @override
  String get aniXSentPublic =>
      'Everyone sees it after it is approved. We\'ll let you know when AniX answers.';

  @override
  String get aniXSentPrivate =>
      'Only you and AniX see it. We\'ll let you know when it answers.';

  @override
  String get aniXSeeMine => 'See mine';

  @override
  String get aniXShowsAfterApproval => 'Everyone sees it after it is approved.';

  @override
  String get aniXReportTitle => 'What\'s wrong?';

  @override
  String get aniXReportSpam => 'Spam or advertising';

  @override
  String get aniXReportAbuse => 'Insults or harassment';

  @override
  String get aniXReportSpoiler => 'Spoiler without warning';

  @override
  String get aniXReportOther => 'Something else';

  @override
  String get aniXReported => 'Report sent';

  @override
  String get aniXBlock => 'Block this person';

  @override
  String get aniXBlockHint => 'You no longer see what they write here';

  @override
  String get aniXBlockedDone => 'Person blocked';

  @override
  String get aniXBlockedPeople => 'Blocked people';

  @override
  String get aniXUnblock => 'Unblock';

  @override
  String get aniXDeleteQuestion => 'Delete it?';

  @override
  String get aniXDeleteExplanation =>
      'The replies go with it. This can\'t be undone.';

  @override
  String get aniXDeleteReplyExplanation => 'This can\'t be undone.';

  @override
  String get aniXDeleted => 'Deleted';

  @override
  String get aniXErase => 'Delete my forum data';

  @override
  String get aniXEraseQuestion => 'Delete everything in the forum?';

  @override
  String get aniXEraseExplanation =>
      'What was written and voted on this phone, in AniX\'s forum, goes away, and this can\'t be undone. Your AniList account doesn\'t change.';

  @override
  String get aniXErased => 'Forum data deleted';

  @override
  String get aniXTermsMessage =>
      'What you write in AniX\'s forum shows with your AniList name and picture. If it is for everyone, only after it is approved. No harassment, hate, threats, sexual content, spam or anything illegal.';

  @override
  String get aniXKeeps => 'What the forum keeps';

  @override
  String get aniXKeepsName => 'Your AniList name and picture';

  @override
  String get aniXKeepsPosts => 'What you write and your votes';

  @override
  String get aniXKeepsNoAccess =>
      'Never access to your account, nor your lists';

  @override
  String get aniXKeepsOnlyHere =>
      '“Yours” only opens on this phone. If you change phones or reinstall the app, you no longer see what you wrote';

  @override
  String get aniXKeepsErase =>
      'You delete everything whenever you want, in “Yours”';

  @override
  String get helpAndSuggestions => 'Help and suggestions';

  @override
  String get helpAndSuggestionsSubtitle => 'Ideas, problems and questions';

  @override
  String get aniXErrorUnavailable =>
      'The forum is not answering now. Try again later.';

  @override
  String get aniXErrorNotFound => 'This is no longer here.';

  @override
  String get aniXErrorLimit =>
      'You sent a lot already. Wait for AniX to see it or try again tomorrow.';

  @override
  String get aniXErrorTooFast => 'Too fast. Try again in a minute.';

  @override
  String get aniXErrorTooLong => 'The text is too long.';

  @override
  String get aniXErrorBanned => 'You can no longer write in this forum.';

  @override
  String get aniXErrorLocked => 'This discussion no longer takes replies.';

  @override
  String get aniXErrorNotOpen => 'This was not published yet.';

  @override
  String get aniXErrorKey =>
      'The phone couldn\'t save what opens your posts. Try again.';

  @override
  String get aniXSignIn => 'Sign in with your AniList account to take part.';

  @override
  String aniXPublicKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Public suggestion',
      'problem': 'Public problem',
      'question': 'Public question',
      'criticism': 'Public criticism',
      'other': 'Public, other topic',
    });
    return '$_temp0';
  }

  @override
  String aniXPrivateKind(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'suggestion': 'Private suggestion',
      'problem': 'Private problem',
      'question': 'Private question',
      'criticism': 'Private criticism',
      'other': 'Private, other topic',
    });
    return '$_temp0';
  }

  @override
  String get aniXSeen => 'Everyone sees it';

  @override
  String get aniXMoreOptions => 'More options';

  @override
  String get aniXNewAnswer => 'News from AniX';

  @override
  String get aniXModeration => 'Moderation';

  @override
  String aniXWaitingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waiting',
      one: '1 waiting',
      zero: 'Nothing waiting',
    );
    return '$_temp0';
  }

  @override
  String get aniXWaitsForYou => 'Something waits for you';

  @override
  String get aniXQueueEmptyTitle => 'All caught up';

  @override
  String get aniXQueueEmptyMessage => 'Nothing waits for you now.';

  @override
  String get aniXQueueNext => 'After this one';

  @override
  String get aniXQueueReply => 'Reply';

  @override
  String aniXQueueIn(String title) {
    return 'In “$title”';
  }

  @override
  String aniXQueueReport(String reasons) {
    return 'Reported: $reasons';
  }

  @override
  String get aniXApprove => 'Approve';

  @override
  String get aniXApproveOnly => 'Just approve';

  @override
  String get aniXApproveAndAnswer => 'Approve and answer';

  @override
  String get aniXRefuse => 'Refuse';

  @override
  String get aniXRefuseTitle => 'Why refuse it?';

  @override
  String get aniXRefuseExplanation =>
      'The person sees the reason and can talk to AniX.';

  @override
  String get aniXRefuseOffTopic => 'Off topic';

  @override
  String get aniXRefuseDuplicate => 'There is one like it';

  @override
  String get aniXRefuseOffensive => 'Offensive or spam';

  @override
  String get aniXRefuseOther => 'Another reason';

  @override
  String get aniXRefuseWrite => 'You write it';

  @override
  String get aniXRefuseHint => 'What the person will read';

  @override
  String get aniXKeep => 'Keep it';

  @override
  String get aniXDeleteAndBan => 'Delete and ban the person';

  @override
  String get aniXBanQuestion => 'Ban this person?';

  @override
  String get aniXBanExplanation =>
      'This is deleted for good, the rest they wrote stops showing, and they can no longer write in AniX\'s forum.';

  @override
  String get aniXBan => 'Ban';

  @override
  String get aniXBanned => 'Person banned';

  @override
  String get aniXLater => 'Later';

  @override
  String get aniXNoAnswerNeeded => 'Needs no answer';

  @override
  String get aniXAnswerAs => 'Answer as AniX';

  @override
  String get aniXProgress => 'Progress';

  @override
  String get aniXChangeProgress => 'Change progress';

  @override
  String get aniXPublishAndAnswer => 'Publish and answer';

  @override
  String get aniXLock => 'Close to replies';

  @override
  String get aniXUnlock => 'Open to replies';

  @override
  String get aniXPublished => 'Published';

  @override
  String get aniXRefusedDone => 'Refused';

  @override
  String get aniXKept => 'Kept';

  @override
  String get aniXAnswerSent => 'Answer sent';

  @override
  String get aniXSaved => 'Changed';

  @override
  String aniXPrivateWith(String name) {
    return 'Only $name and AniX see this conversation';
  }

  @override
  String get aniXTeamOnly =>
      'This phone speaks as AniX, so it doesn\'t write, vote or like as a person.';

  @override
  String get aniXPaired => 'This phone now moderates AniX\'s forum';

  @override
  String get aniXStopModerating => 'Stop moderating on this phone';

  @override
  String get aniXStopExplanation =>
      'Its answers stay. To moderate again you need another QR.';

  @override
  String get aniXStop => 'Stop';

  @override
  String get aniXErrorCode =>
      'This code no longer works. Make another one on the computer.';

  @override
  String get aniXAlertsChannel => 'AniX forum';

  @override
  String get aniXAlertsChannelDescription => 'When AniX answers what you wrote';

  @override
  String get aniXAnnouncement => 'Announcement';

  @override
  String get aniXAnnouncements => 'Announcements';

  @override
  String get aniXAnnounceAsk => 'News to tell?';

  @override
  String get aniXAnnounce => 'Announce';

  @override
  String get aniXAnnounceNew => 'New announcement';

  @override
  String get aniXAnnounceCorrect => 'Correct the announcement';

  @override
  String get aniXAnnounceNote =>
      'One language is enough. Everyone who uses the app gets a notification.';

  @override
  String get aniXAnnounceCorrectNote => 'Nobody is notified again.';

  @override
  String aniXAnnounceMissing(String language) {
    return 'The title or the text is missing in $language.';
  }

  @override
  String get aniXAnnouncePublish => 'Publish';

  @override
  String get aniXAnnounced => 'Announcement published';

  @override
  String get aniXAnnouncementsEmpty => 'No announcements yet';

  @override
  String get aniXAnnouncementsEmptyMessage =>
      'News about the app show up here.';

  @override
  String get aniXAnnouncementsError => 'Couldn\'t load the announcements';

  @override
  String get aniXDeleteAnnouncement =>
      'It goes away for everyone and can\'t be undone.';

  @override
  String get aniXAnnouncementsChannel => 'AniX announcements';

  @override
  String get aniXAnnouncementsChannelDescription =>
      'News about the app, now and then';

  @override
  String get notifAnnouncements => 'AniX announcements';

  @override
  String get notifAnnouncementsSubtitle => 'News about the app';

  @override
  String get aniXGuideTitle => 'This forum is about the app';

  @override
  String get aniXGuideMessage =>
      'The one about anime and manga is AniList\'s, next to it.';

  @override
  String get aniXGuideWrite => 'Write';

  @override
  String get aniXGuideWriteMessage =>
      'A suggestion, a problem, a question or criticism.';

  @override
  String get aniXGuideVote => 'Vote';

  @override
  String get aniXGuideVoteMessage => 'The most voted suggestions come first.';

  @override
  String get aniXGuideAnswer => 'Get an answer';

  @override
  String get aniXGuideAnswerMessage =>
      'AniX answers here and notifies your phone.';

  @override
  String hoursCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String minutesCount(int count) {
    return '$count min';
  }

  @override
  String chaptersCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString chapters',
      one: '1 chapter',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String yearsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String amountInSpan(String amount, String span) {
    return '$amount in $span';
  }

  @override
  String meanOf(String score) {
    return 'Mean $score';
  }

  @override
  String sinceDate(String date) {
    return 'Since $date';
  }

  @override
  String get noFinishDate => 'No date';

  @override
  String listEpisodesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes remaining',
      one: '1 episode remaining',
    );
    return '$_temp0';
  }

  @override
  String listHoursRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours remaining',
      one: '1 hour remaining',
    );
    return '$_temp0';
  }

  @override
  String listHoursToWatch(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours to watch',
      one: '1 hour to watch',
    );
    return '$_temp0';
  }

  @override
  String listHoursToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours to finish',
      one: '1 hour to finish',
    );
    return '$_temp0';
  }

  @override
  String listHoursWatched(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours watched',
      one: '1 hour watched',
    );
    return '$_temp0';
  }

  @override
  String listEpisodeOf(String episode, int total) {
    return 'Episode $episode of $total';
  }

  @override
  String listChapterOf(String chapter, int total) {
    return 'Chapter $chapter of $total';
  }

  @override
  String listEpisode(String episode) {
    return 'Episode $episode';
  }

  @override
  String listChapter(String chapter) {
    return 'Chapter $chapter';
  }

  @override
  String listEpisodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes left',
      one: '1 episode left',
    );
    return '$_temp0';
  }

  @override
  String listChaptersLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chapters left',
      one: '1 chapter left',
    );
    return '$_temp0';
  }

  @override
  String listNextToday(String time) {
    return 'Next today at $time';
  }

  @override
  String listNextInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Next in $days days',
      one: 'Next tomorrow',
    );
    return '$_temp0';
  }

  @override
  String listNextInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Next in $weeks weeks',
      one: 'Next in 1 week',
    );
    return '$_temp0';
  }

  @override
  String get listBestPickToday => 'Your best pick today';

  @override
  String listNumberOf(String number, int total) {
    return '$number of $total';
  }

  @override
  String listEpisodeShort(String number) {
    return 'Ep $number';
  }

  @override
  String listChapterShort(String number) {
    return 'Ch $number';
  }

  @override
  String listEpisodesShort(int count) {
    return '$count ep';
  }

  @override
  String listChaptersShort(int count) {
    return '$count ch';
  }

  @override
  String get listSoon => 'Soon';

  @override
  String get listDone => 'Done';

  @override
  String listComesToday(String time) {
    return 'today, $time';
  }

  @override
  String listComesInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'in $days days',
      one: 'tomorrow',
    );
    return '$_temp0';
  }

  @override
  String listComesInWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'in $weeks weeks',
      one: 'in 1 week',
    );
    return '$_temp0';
  }

  @override
  String get listStarted => 'Started';

  @override
  String get listYourLists => 'Your lists';

  @override
  String get friendsLists => 'Friends\' lists';

  @override
  String get friendsListsHint => 'What they\'re watching now';

  @override
  String friendsSearchAniList(String name) {
    return 'Search AniList for \"$name\"';
  }

  @override
  String get friendsNoneFound => 'You don\'t follow anyone by that name.';

  @override
  String get friendsListsEmptyTitle => 'You don\'t follow anyone yet';

  @override
  String get friendsListsEmptyMessage =>
      'The lists of the people you follow show up here.';

  @override
  String inCommonWith(int count, String name) {
    return '$count in common with $name';
  }

  @override
  String onYourListAs(String status) {
    return 'On your list: $status';
  }

  @override
  String listStoppedAt(int number) {
    return 'Stopped at $number';
  }

  @override
  String listStoppedAtOf(int number, int total) {
    return 'Stopped at $number of $total';
  }

  @override
  String addToPlanningHint(String title) {
    return 'Add $title to Planning';
  }

  @override
  String get sheetAllWatched => 'All watched';

  @override
  String get sheetAllRead => 'All read';

  @override
  String sheetFinishedOn(String date) {
    return 'Finished $date';
  }

  @override
  String get sheetDragToScore => 'Drag to give a score';

  @override
  String sheetSameScoreAs(String title) {
    return 'Same as $title';
  }

  @override
  String get sheetFirstWithScore => 'The first with this score';

  @override
  String get sheetFirstScore => 'Your first score';

  @override
  String get sheetCompare => 'Not sure? Compare';

  @override
  String get sheetScoreByCategory => 'Score by category';

  @override
  String get sheetMore => 'Dates, notes and more';

  @override
  String get sheetTapToRemove => 'Tap again to remove';

  @override
  String get duelQuestion => 'Which did you like more?';

  @override
  String get duelSame => 'About the same';

  @override
  String duelBetween(String below, String above) {
    return 'Between $below and $above';
  }

  @override
  String duelLevel(String title) {
    return 'Level with $title';
  }

  @override
  String duelBest(String title) {
    return 'Above $title, your best so far';
  }

  @override
  String duelLowest(String title) {
    return 'Below $title, your lowest so far';
  }

  @override
  String duelUse(String score) {
    return 'Use $score';
  }

  @override
  String get duelAgain => 'Play again';

  @override
  String momentToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount episodes to go',
      one: '$amount episode to go',
    );
    return '$_temp0';
  }

  @override
  String momentChaptersToGo(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount chapters to go',
      one: '$amount chapter to go',
    );
    return '$_temp0';
  }

  @override
  String get momentReached => 'You made it';

  @override
  String momentToFinish(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count episodes to finish',
      one: '1 episode to finish',
    );
    return '$_temp0';
  }

  @override
  String get momentFinished => 'You finished';

  @override
  String get momentRemember => 'Remember this one?';

  @override
  String momentStoppedAt(String title, int episode) {
    return 'Episode $episode, $title';
  }

  @override
  String get momentWelcomeBack => 'Welcome back to';

  @override
  String momentLastMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You finished $count titles',
      one: 'You finished 1 title',
    );
    return '$_temp0';
  }

  @override
  String momentInMonth(String month) {
    return 'in $month';
  }

  @override
  String momentHoursInAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours in all',
      one: '1 hour in all',
    );
    return '$_temp0';
  }

  @override
  String momentAnniversary(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years ago, you finished',
      one: 'One year ago, you finished',
    );
    return '$_temp0';
  }

  @override
  String get momentLastTitle => 'Almost out of anime';

  @override
  String momentPlanned(int count, String list) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count titles waiting in $list',
      one: '1 title waiting in $list',
    );
    return '$_temp0';
  }

  @override
  String get stateNothingInProgress => 'Nothing in progress';

  @override
  String stateStartPlanned(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pick up one of your $count planned titles.',
      one: 'Pick up the title you planned.',
    );
    return '$_temp0';
  }

  @override
  String stateSeeAllPlanned(int count) {
    return 'See all $count planned';
  }

  @override
  String get stateFindToWatch => 'Find something to watch in Explore.';

  @override
  String get stateFindToRead => 'Find something to read in Explore.';

  @override
  String get stateNothingPlanned => 'Nothing planned';

  @override
  String get stateNothingPlannedBody =>
      'Save titles in Explore to start later.';

  @override
  String get stateNothingFinished => 'Nothing finished yet';

  @override
  String get stateNothingFinishedBody =>
      'What you finish comes here, with the time it took.';

  @override
  String get stateNothingPaused => 'Nothing on hold';

  @override
  String get stateNothingPausedBody =>
      'What you pause waits here, where you stopped.';

  @override
  String get stateNothingDropped => 'Nothing dropped';

  @override
  String get stateNothingDroppedBody => 'What you give up on stays here.';

  @override
  String get stateListEmpty => 'Your list is empty';

  @override
  String get stateListEmptyBody =>
      'Find something in Explore, or bring your list from MyAnimeList.';

  @override
  String get stateNotOnList => 'Not on your list';

  @override
  String get stateSearchInExplore => 'Search in Explore';

  @override
  String stateNothingIn(String list) {
    return 'Nothing in $list';
  }

  @override
  String stateFoundIn(String list) {
    return 'In $list';
  }

  @override
  String get stateNoMatch => 'No title matches';

  @override
  String get stateNoMatchBody => 'Remove a filter to see more titles.';

  @override
  String get stateLoadError => 'Couldn\'t load your list';

  @override
  String get stateOffline =>
      'You are offline. Check your connection and try again.';

  @override
  String get stateAniListDown => 'AniList is not answering right now.';

  @override
  String get stateAniListDownMine =>
      'AniList is not answering right now. Your list is safe there.';

  @override
  String get stateUpdating => 'Updating…';

  @override
  String get stateSignedOut => 'Your lists live here';

  @override
  String get stateSignedOutBody =>
      'Sign in with AniList to keep track of what you watch and read.';

  @override
  String get newsTag => 'AniX updated';

  @override
  String get newsRework => 'A new AniX';

  @override
  String get newsReworkMessage =>
      'List rework done. Explore, Feed and Profile are next.';

  @override
  String get newsList => 'Your List, all new';

  @override
  String get newsListMessage => 'Fewer boxes, more covers.';

  @override
  String get newsDuel => 'Not sure of the score?';

  @override
  String get newsDuelMessage => 'Compare two titles and find it.';

  @override
  String get newsAniXForum => 'Talk to AniX';

  @override
  String get newsAniXForumMessage =>
      'Suggest, report a problem, tell us what you think.';

  @override
  String get newsStart => 'Start';
}
