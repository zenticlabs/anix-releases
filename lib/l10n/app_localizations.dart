import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @timeAgoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String timeAgoMinutes(int minutes);

  /// No description provided for @timeAgoHours.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String timeAgoHours(int hours);

  /// No description provided for @timeAgoDays.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String timeAgoDays(int days);

  /// No description provided for @deleteActivitiesQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} activities?'**
  String deleteActivitiesQuestion(int count);

  /// No description provided for @deleteActivityQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete activity?'**
  String get deleteActivityQuestion;

  /// No description provided for @deleteActivitiesExplanation.
  ///
  /// In en, this message translates to:
  /// **'This removes the selected activities from AniList.'**
  String get deleteActivitiesExplanation;

  /// No description provided for @deleteActivityExplanation.
  ///
  /// In en, this message translates to:
  /// **'This removes your activity from AniList.'**
  String get deleteActivityExplanation;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteCommentQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete comment?'**
  String get deleteCommentQuestion;

  /// No description provided for @deleteCommentExplanation.
  ///
  /// In en, this message translates to:
  /// **'This removes your comment from AniList.'**
  String get deleteCommentExplanation;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @repliesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get repliesEmptyTitle;

  /// No description provided for @repliesEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Be the first to reply to this activity.'**
  String get repliesEmptyMessage;

  /// No description provided for @loadMoreComments.
  ///
  /// In en, this message translates to:
  /// **'Load more comments'**
  String get loadMoreComments;

  /// No description provided for @repliesSignInPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to comment.'**
  String get repliesSignInPrompt;

  /// No description provided for @replyHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get replyHint;

  /// No description provided for @sendComment.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get sendComment;

  /// No description provided for @feedStatusPosted.
  ///
  /// In en, this message translates to:
  /// **'Status posted to AniList!'**
  String get feedStatusPosted;

  /// No description provided for @activityNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'Activity notifications on.'**
  String get activityNotificationsOn;

  /// No description provided for @activityNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Activity notifications off.'**
  String get activityNotificationsOff;

  /// No description provided for @deleteOneActivityFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete 1 activity.'**
  String get deleteOneActivityFailed;

  /// No description provided for @deleteActivitiesFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete {count} activities.'**
  String deleteActivitiesFailed(int count);

  /// No description provided for @feedTitle.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feedTitle;

  /// No description provided for @feedGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Social Feed'**
  String get feedGuestTitle;

  /// No description provided for @feedGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to follow what your friends are watching and compare profiles.'**
  String get feedGuestMessage;

  /// No description provided for @signInWithAniList.
  ///
  /// In en, this message translates to:
  /// **'Sign in with AniList'**
  String get signInWithAniList;

  /// No description provided for @feedLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the feed'**
  String get feedLoadError;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent activity'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'When people you follow update a list or post, it shows up here.'**
  String get feedEmptyMessage;

  /// No description provided for @searchUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Find users'**
  String get searchUsersTitle;

  /// No description provided for @searchUsersHint.
  ///
  /// In en, this message translates to:
  /// **'Type an AniList @username...'**
  String get searchUsersHint;

  /// No description provided for @searchUsersIntro.
  ///
  /// In en, this message translates to:
  /// **'Search by username to visit a profile, follow or compare tastes.'**
  String get searchUsersIntro;

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found.'**
  String get noUsersFound;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @animeOnListCount.
  ///
  /// In en, this message translates to:
  /// **'{count} anime on list'**
  String animeOnListCount(int count);

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @oneComment.
  ///
  /// In en, this message translates to:
  /// **'1 comment'**
  String get oneComment;

  /// No description provided for @commentsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} comments'**
  String commentsCount(int count);

  /// No description provided for @deleteActivity.
  ///
  /// In en, this message translates to:
  /// **'Delete activity'**
  String get deleteActivity;

  /// No description provided for @deleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get deleteComment;

  /// No description provided for @findPeople.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get findPeople;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @muteActivity.
  ///
  /// In en, this message translates to:
  /// **'Mute activity'**
  String get muteActivity;

  /// No description provided for @followActivity.
  ///
  /// In en, this message translates to:
  /// **'Get notifications for this activity'**
  String get followActivity;

  /// No description provided for @feedDeckRowEp.
  ///
  /// In en, this message translates to:
  /// **'Ep. {range}'**
  String feedDeckRowEp(String range);

  /// No description provided for @feedDeckRowCh.
  ///
  /// In en, this message translates to:
  /// **'Ch. {range}'**
  String feedDeckRowCh(String range);

  /// No description provided for @feedDeckShowActivities.
  ///
  /// In en, this message translates to:
  /// **'Show {count} activities'**
  String feedDeckShowActivities(int count);

  /// No description provided for @collapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get collapse;

  /// No description provided for @feedNoFollowing.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow anyone yet. Tap + to find people on AniList.'**
  String get feedNoFollowing;

  /// No description provided for @watchingNow.
  ///
  /// In en, this message translates to:
  /// **'Watching now'**
  String get watchingNow;

  /// No description provided for @tryLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Try loading more'**
  String get tryLoadMore;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @oneSelected.
  ///
  /// In en, this message translates to:
  /// **'1 selected'**
  String get oneSelected;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @statusHint.
  ///
  /// In en, this message translates to:
  /// **'Write a status...'**
  String get statusHint;

  /// No description provided for @statusMinLength.
  ///
  /// In en, this message translates to:
  /// **'Min. 5 characters'**
  String get statusMinLength;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get publish;

  /// No description provided for @signInToEditList.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to add or edit titles.'**
  String get signInToEditList;

  /// No description provided for @invalidLink.
  ///
  /// In en, this message translates to:
  /// **'Invalid link.'**
  String get invalidLink;

  /// No description provided for @openOnAniList.
  ///
  /// In en, this message translates to:
  /// **'Open on AniList'**
  String get openOnAniList;

  /// No description provided for @favoriteAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get favoriteAdd;

  /// No description provided for @favoriteRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get favoriteRemove;

  /// No description provided for @signInToFavorite.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to save favorites.'**
  String get signInToFavorite;

  /// No description provided for @whereToWatch.
  ///
  /// In en, this message translates to:
  /// **'Where to watch'**
  String get whereToWatch;

  /// No description provided for @whereToRead.
  ///
  /// In en, this message translates to:
  /// **'Where to read'**
  String get whereToRead;

  /// No description provided for @linkLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get linkLanguageArabic;

  /// No description provided for @linkLanguageChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get linkLanguageChinese;

  /// No description provided for @linkLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get linkLanguageEnglish;

  /// No description provided for @linkLanguageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get linkLanguageFrench;

  /// No description provided for @linkLanguageGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get linkLanguageGerman;

  /// No description provided for @linkLanguageItalian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get linkLanguageItalian;

  /// No description provided for @linkLanguageJapanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get linkLanguageJapanese;

  /// No description provided for @linkLanguageKorean.
  ///
  /// In en, this message translates to:
  /// **'Korean'**
  String get linkLanguageKorean;

  /// No description provided for @linkLanguagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get linkLanguagePortuguese;

  /// No description provided for @linkLanguageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get linkLanguageSpanish;

  /// No description provided for @linkLanguageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get linkLanguageIndonesian;

  /// No description provided for @linkLanguageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get linkLanguageRussian;

  /// No description provided for @linkLanguageThai.
  ///
  /// In en, this message translates to:
  /// **'Thai'**
  String get linkLanguageThai;

  /// No description provided for @linkLanguageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get linkLanguageVietnamese;

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add to List'**
  String get addToList;

  /// No description provided for @detailLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load details'**
  String get detailLoadError;

  /// No description provided for @detailFollowingTitle.
  ///
  /// In en, this message translates to:
  /// **'People you follow'**
  String get detailFollowingTitle;

  /// No description provided for @detailNextEpisode.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode} airs in {countdown}'**
  String detailNextEpisode(int episode, String countdown);

  /// No description provided for @staff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get staff;

  /// No description provided for @detailRelations.
  ///
  /// In en, this message translates to:
  /// **'Relations'**
  String get detailRelations;

  /// No description provided for @detailRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get detailRecommendations;

  /// No description provided for @synopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get synopsis;

  /// No description provided for @seeLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get seeLess;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @navList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get navList;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navFeed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get navFeed;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @savedToYourList.
  ///
  /// In en, this message translates to:
  /// **'{title} saved to your list.'**
  String savedToYourList(String title);

  /// No description provided for @addToListFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add to list: {error}'**
  String addToListFailed(String error);

  /// No description provided for @switchUser.
  ///
  /// In en, this message translates to:
  /// **'Switch user'**
  String get switchUser;

  /// No description provided for @duoLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the comparison'**
  String get duoLoadError;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @duoTabShared.
  ///
  /// In en, this message translates to:
  /// **'In Common ({count})'**
  String duoTabShared(int count);

  /// No description provided for @duoTabExclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive ({count})'**
  String duoTabExclusive(int count);

  /// No description provided for @onYourList.
  ///
  /// In en, this message translates to:
  /// **'On your list'**
  String get onYourList;

  /// No description provided for @duoNoExclusiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No exclusive titles'**
  String get duoNoExclusiveTitle;

  /// No description provided for @duoNoExclusiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Every title from this user is already on your list.'**
  String get duoNoExclusiveMessage;

  /// No description provided for @duoSearchExclusiveHint.
  ///
  /// In en, this message translates to:
  /// **'Search @{name}\'s exclusives...'**
  String duoSearchExclusiveHint(String name);

  /// No description provided for @duoFilterExclusive.
  ///
  /// In en, this message translates to:
  /// **'Filter exclusives'**
  String get duoFilterExclusive;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @nothingFoundHint.
  ///
  /// In en, this message translates to:
  /// **'Try clearing the filters or changing the search.'**
  String get nothingFoundHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @duoAffinityTitle.
  ///
  /// In en, this message translates to:
  /// **'Affinity: {percent}%'**
  String duoAffinityTitle(int percent);

  /// No description provided for @duoAffinityExplanation.
  ///
  /// In en, this message translates to:
  /// **'Compares your scores (allowing for who is stricter), genres, titles in common and favorites.'**
  String get duoAffinityExplanation;

  /// No description provided for @duoScoreAlignment.
  ///
  /// In en, this message translates to:
  /// **'Score alignment (45%)'**
  String get duoScoreAlignment;

  /// No description provided for @duoScoreAlignmentDetail.
  ///
  /// In en, this message translates to:
  /// **'Relative: {relative}% • Direct: {direct}%'**
  String duoScoreAlignmentDetail(int relative, int direct);

  /// No description provided for @duoGenreProfile.
  ///
  /// In en, this message translates to:
  /// **'Genre profile (25%)'**
  String get duoGenreProfile;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @duoActiveOverlap.
  ///
  /// In en, this message translates to:
  /// **'Active overlap (20%)'**
  String get duoActiveOverlap;

  /// No description provided for @duoActiveOverlapDetail.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 active title in common} other{{count} active titles in common}}'**
  String duoActiveOverlapDetail(int count);

  /// No description provided for @duoCommitmentFavorites.
  ///
  /// In en, this message translates to:
  /// **'Commitment & favorites (10%)'**
  String get duoCommitmentFavorites;

  /// No description provided for @duoSharedFavorites.
  ///
  /// In en, this message translates to:
  /// **'{count} favorite(s) in common'**
  String duoSharedFavorites(int count);

  /// No description provided for @duoClashes.
  ///
  /// In en, this message translates to:
  /// **'Clashes (high score vs dropped)'**
  String get duoClashes;

  /// No description provided for @duoSharedMean.
  ///
  /// In en, this message translates to:
  /// **'Shared mean (0–10 scale)'**
  String get duoSharedMean;

  /// No description provided for @scoreVsScore.
  ///
  /// In en, this message translates to:
  /// **'{mine} vs {theirs}'**
  String scoreVsScore(String mine, String theirs);

  /// No description provided for @watchingTogether.
  ///
  /// In en, this message translates to:
  /// **'Watching together'**
  String get watchingTogether;

  /// No description provided for @readingTogether.
  ///
  /// In en, this message translates to:
  /// **'Reading together'**
  String get readingTogether;

  /// No description provided for @affinity.
  ///
  /// In en, this message translates to:
  /// **'Affinity'**
  String get affinity;

  /// No description provided for @inCommon.
  ///
  /// In en, this message translates to:
  /// **'In common'**
  String get inCommon;

  /// No description provided for @inScores.
  ///
  /// In en, this message translates to:
  /// **'In scores'**
  String get inScores;

  /// No description provided for @duoMostWatchedTogether.
  ///
  /// In en, this message translates to:
  /// **'Most watched together: '**
  String get duoMostWatchedTogether;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @format.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get format;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @genre.
  ///
  /// In en, this message translates to:
  /// **'Genre'**
  String get genre;

  /// No description provided for @duoNoFiltersAvailable.
  ///
  /// In en, this message translates to:
  /// **'No format or genre available for this list.'**
  String get duoNoFiltersAvailable;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply filters'**
  String get applyFilters;

  /// No description provided for @viewMode.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get viewMode;

  /// No description provided for @noScore.
  ///
  /// In en, this message translates to:
  /// **'No score'**
  String get noScore;

  /// No description provided for @duoCompletedWithTotal.
  ///
  /// In en, this message translates to:
  /// **'Completed ({total} {unit})'**
  String duoCompletedWithTotal(int total, String unit);

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @planning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get planning;

  /// No description provided for @pausedProgress.
  ///
  /// In en, this message translates to:
  /// **'Paused • {progress} {unit}'**
  String pausedProgress(int progress, String unit);

  /// No description provided for @droppedProgress.
  ///
  /// In en, this message translates to:
  /// **'Dropped • {progress} {unit}'**
  String droppedProgress(int progress, String unit);

  /// No description provided for @duoNoSharedTitle.
  ///
  /// In en, this message translates to:
  /// **'No titles in common'**
  String get duoNoSharedTitle;

  /// No description provided for @duoNoSharedMessage.
  ///
  /// In en, this message translates to:
  /// **'No titles in common were found between the lists.'**
  String get duoNoSharedMessage;

  /// No description provided for @duoSearchSharedHint.
  ///
  /// In en, this message translates to:
  /// **'Search in common...'**
  String get duoSearchSharedHint;

  /// No description provided for @duoFilterShared.
  ///
  /// In en, this message translates to:
  /// **'Filter in common'**
  String get duoFilterShared;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFriShort;

  /// No description provided for @weekdaySatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySatShort;

  /// No description provided for @weekdaySunShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySunShort;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @myList.
  ///
  /// In en, this message translates to:
  /// **'My List'**
  String get myList;

  /// No description provided for @calendarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the calendar'**
  String get calendarLoadError;

  /// No description provided for @calendarNoFilteredReleases.
  ///
  /// In en, this message translates to:
  /// **'No filtered releases'**
  String get calendarNoFilteredReleases;

  /// No description provided for @calendarNothingFromList.
  ///
  /// In en, this message translates to:
  /// **'No anime from your list airs an episode on this day.'**
  String get calendarNothingFromList;

  /// No description provided for @calendarNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'No episodes scheduled for this day.'**
  String get calendarNothingScheduled;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @searchAnimeHint.
  ///
  /// In en, this message translates to:
  /// **'Search anime...'**
  String get searchAnimeHint;

  /// No description provided for @searchMangaHint.
  ///
  /// In en, this message translates to:
  /// **'Search manga...'**
  String get searchMangaHint;

  /// No description provided for @searchTitlesHint.
  ///
  /// In en, this message translates to:
  /// **'Search anime and manga...'**
  String get searchTitlesHint;

  /// No description provided for @mediaType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get mediaType;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @sortAndFilter.
  ///
  /// In en, this message translates to:
  /// **'Sort and filter'**
  String get sortAndFilter;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load'**
  String get couldNotLoad;

  /// No description provided for @trendingNow.
  ///
  /// In en, this message translates to:
  /// **'Trending now'**
  String get trendingNow;

  /// No description provided for @seasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Season: {season} {year}'**
  String seasonTitle(String season, int year);

  /// No description provided for @seasonName.
  ///
  /// In en, this message translates to:
  /// **'{season} {year}'**
  String seasonName(String season, int year);

  /// No description provided for @becauseYouLiked.
  ///
  /// In en, this message translates to:
  /// **'Because you liked {title}'**
  String becauseYouLiked(String title);

  /// No description provided for @previousSeason.
  ///
  /// In en, this message translates to:
  /// **'Previous season'**
  String get previousSeason;

  /// No description provided for @nextSeason.
  ///
  /// In en, this message translates to:
  /// **'Next season'**
  String get nextSeason;

  /// No description provided for @searchThisList.
  ///
  /// In en, this message translates to:
  /// **'Search this list'**
  String get searchThisList;

  /// No description provided for @premieresOn.
  ///
  /// In en, this message translates to:
  /// **'Premieres {date}'**
  String premieresOn(String date);

  /// No description provided for @topRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get topRated;

  /// No description provided for @searchError.
  ///
  /// In en, this message translates to:
  /// **'Search error'**
  String get searchError;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get noResults;

  /// No description provided for @noResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Try different search terms or remove some filters.'**
  String get noResultsHint;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @anyYear.
  ///
  /// In en, this message translates to:
  /// **'Any year'**
  String get anyYear;

  /// No description provided for @applyFiltersTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFiltersTitle;

  /// No description provided for @welcomeHi.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}!'**
  String welcomeHi(String name);

  /// No description provided for @welcomeList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{I brought your title. How do you want to see it?} other{I brought your {count} titles. How do you want to see them?}}'**
  String welcomeList(int count);

  /// No description provided for @welcomeKeep.
  ///
  /// In en, this message translates to:
  /// **'Looks good'**
  String get welcomeKeep;

  /// No description provided for @welcomeNew.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}!'**
  String welcomeNew(String name);

  /// No description provided for @welcomeNewMessage.
  ///
  /// In en, this message translates to:
  /// **'Found one you\'ve already seen?\nTap it and your list begins.'**
  String get welcomeNewMessage;

  /// No description provided for @welcomeGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get welcomeGotIt;

  /// No description provided for @welcomeFromMal.
  ///
  /// In en, this message translates to:
  /// **'I use MyAnimeList'**
  String get welcomeFromMal;

  /// No description provided for @welcomeBar.
  ///
  /// In en, this message translates to:
  /// **'And the bar down here?'**
  String get welcomeBar;

  /// No description provided for @welcomeBarMessage.
  ///
  /// In en, this message translates to:
  /// **'You can change it later in the settings.'**
  String get welcomeBarMessage;

  /// No description provided for @welcomeAlerts.
  ///
  /// In en, this message translates to:
  /// **'Want to be notified?'**
  String get welcomeAlerts;

  /// No description provided for @welcomeAlertsMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn off the ones you don\'t want.'**
  String get welcomeAlertsMessage;

  /// No description provided for @welcomeAlertsEpisodes.
  ///
  /// In en, this message translates to:
  /// **'New episodes'**
  String get welcomeAlertsEpisodes;

  /// No description provided for @welcomeAlertsSeasons.
  ///
  /// In en, this message translates to:
  /// **'New seasons'**
  String get welcomeAlertsSeasons;

  /// No description provided for @welcomeAlertsSocial.
  ///
  /// In en, this message translates to:
  /// **'Replies and likes'**
  String get welcomeAlertsSocial;

  /// No description provided for @welcomeAlertsOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get welcomeAlertsOn;

  /// No description provided for @welcomeAlertsNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get welcomeAlertsNotNow;

  /// No description provided for @welcomeAlertsNone.
  ///
  /// In en, this message translates to:
  /// **'Continue without them'**
  String get welcomeAlertsNone;

  /// No description provided for @welcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get welcomeSkip;

  /// No description provided for @listLayoutHeader.
  ///
  /// In en, this message translates to:
  /// **'MY LIST'**
  String get listLayoutHeader;

  /// No description provided for @scoreStyleHeader.
  ///
  /// In en, this message translates to:
  /// **'SCORE STYLE'**
  String get scoreStyleHeader;

  /// No description provided for @navStyleHeader.
  ///
  /// In en, this message translates to:
  /// **'BOTTOM BAR'**
  String get navStyleHeader;

  /// No description provided for @navStyleFloating.
  ///
  /// In en, this message translates to:
  /// **'Floating'**
  String get navStyleFloating;

  /// No description provided for @navStyleFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get navStyleFixed;

  /// No description provided for @onboardingTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get onboardingTrack;

  /// No description provided for @onboardingEpisodes.
  ///
  /// In en, this message translates to:
  /// **'New episodes'**
  String get onboardingEpisodes;

  /// No description provided for @onboardingCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get onboardingCompare;

  /// No description provided for @onboardingTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Always know where you left off.'**
  String get onboardingTrackTitle;

  /// No description provided for @onboardingTrackMessage.
  ///
  /// In en, this message translates to:
  /// **'Track anime and manga, and pick up right at the next episode or chapter.'**
  String get onboardingTrackMessage;

  /// No description provided for @onboardingEpisodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Be there when it comes out.'**
  String get onboardingEpisodesTitle;

  /// No description provided for @onboardingEpisodesMessage.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when an episode of something you watch comes out.'**
  String get onboardingEpisodesMessage;

  /// No description provided for @onboardingCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'See how well you two match.'**
  String get onboardingCompareTitle;

  /// No description provided for @onboardingCompareMessage.
  ///
  /// In en, this message translates to:
  /// **'Compare your list with a friend’s and see what you have in common.'**
  String get onboardingCompareMessage;

  /// No description provided for @onboardingDemoEpisodeOut.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode} is out'**
  String onboardingDemoEpisodeOut(int episode);

  /// No description provided for @onboardingDemoPair.
  ///
  /// In en, this message translates to:
  /// **'You and mika'**
  String get onboardingDemoPair;

  /// No description provided for @onboardingDemoInCommon.
  ///
  /// In en, this message translates to:
  /// **'{count} titles in common'**
  String onboardingDemoInCommon(int count);

  /// No description provided for @onboardingContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue with AniList'**
  String get onboardingContinue;

  /// No description provided for @onboardingCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get onboardingCreateAccount;

  /// No description provided for @onboardingJustBrowsing.
  ///
  /// In en, this message translates to:
  /// **'Look around first'**
  String get onboardingJustBrowsing;

  /// No description provided for @favoriteInCommon.
  ///
  /// In en, this message translates to:
  /// **'Favorite in common'**
  String get favoriteInCommon;

  /// No description provided for @favoritesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} favorites'**
  String favoritesCount(int count);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @mainWorks.
  ///
  /// In en, this message translates to:
  /// **'Main works'**
  String get mainWorks;

  /// No description provided for @voicedBy.
  ///
  /// In en, this message translates to:
  /// **'Voiced by'**
  String get voicedBy;

  /// No description provided for @voiceRoles.
  ///
  /// In en, this message translates to:
  /// **'Voice roles'**
  String get voiceRoles;

  /// No description provided for @importFromMal.
  ///
  /// In en, this message translates to:
  /// **'Import from MyAnimeList'**
  String get importFromMal;

  /// No description provided for @malProfile.
  ///
  /// In en, this message translates to:
  /// **'MAL profile'**
  String get malProfile;

  /// No description provided for @xmlFile.
  ///
  /// In en, this message translates to:
  /// **'XML file'**
  String get xmlFile;

  /// No description provided for @malUserHint.
  ///
  /// In en, this message translates to:
  /// **'MAL user or link'**
  String get malUserHint;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @overwriteExisting.
  ///
  /// In en, this message translates to:
  /// **'Overwrite existing'**
  String get overwriteExisting;

  /// No description provided for @approximateDates.
  ///
  /// In en, this message translates to:
  /// **'Approximate dates when empty'**
  String get approximateDates;

  /// No description provided for @importCountTo.
  ///
  /// In en, this message translates to:
  /// **'Import {count} to @{username}'**
  String importCountTo(int count, String username);

  /// No description provided for @selectXmlFile.
  ///
  /// In en, this message translates to:
  /// **'Select .xml or .xml.gz'**
  String get selectXmlFile;

  /// No description provided for @importSectionList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get importSectionList;

  /// No description provided for @importFavoritesButton.
  ///
  /// In en, this message translates to:
  /// **'Import {count} favorites'**
  String importFavoritesButton(int count);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @malProfileSummary.
  ///
  /// In en, this message translates to:
  /// **'{anime} anime • {manga} manga • {favorites} favorites'**
  String malProfileSummary(int anime, int manga, int favorites);

  /// No description provided for @changeMalProfile.
  ///
  /// In en, this message translates to:
  /// **'Change profile'**
  String get changeMalProfile;

  /// No description provided for @suriAdviceBigList.
  ///
  /// In en, this message translates to:
  /// **'Big list! Go through the site: it all goes in at once.'**
  String get suriAdviceBigList;

  /// No description provided for @suriAdviceSmallList.
  ///
  /// In en, this message translates to:
  /// **'Small list: you can import it right here.'**
  String get suriAdviceSmallList;

  /// No description provided for @importHowLabel.
  ///
  /// In en, this message translates to:
  /// **'How to import the list'**
  String get importHowLabel;

  /// No description provided for @importPathSiteTitle.
  ///
  /// In en, this message translates to:
  /// **'On the AniList site'**
  String get importPathSiteTitle;

  /// No description provided for @importPathSiteBody.
  ///
  /// In en, this message translates to:
  /// **'It all goes in at once. You save the files and upload them on the site.'**
  String get importPathSiteBody;

  /// No description provided for @importPathRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get importPathRecommended;

  /// No description provided for @importPathAppTitle.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get importPathAppTitle;

  /// No description provided for @importPathAppBody.
  ///
  /// In en, this message translates to:
  /// **'Imports right here, without leaving the app.'**
  String get importPathAppBody;

  /// No description provided for @importPathAppLimit.
  ///
  /// In en, this message translates to:
  /// **'Only for lists of up to {limit} items. This one has {count}.'**
  String importPathAppLimit(int limit, int count);

  /// No description provided for @approximateDatesHint.
  ///
  /// In en, this message translates to:
  /// **'Uses when you added it on MAL'**
  String get approximateDatesHint;

  /// No description provided for @favoritesImportedHere.
  ///
  /// In en, this message translates to:
  /// **'Imported here, through the app'**
  String get favoritesImportedHere;

  /// No description provided for @continueOnSite.
  ///
  /// In en, this message translates to:
  /// **'Continue on the site'**
  String get continueOnSite;

  /// No description provided for @suriSiteFavoritesDone.
  ///
  /// In en, this message translates to:
  /// **'{count} favorites imported! Now just upload the files on the site.'**
  String suriSiteFavoritesDone(int count);

  /// No description provided for @suriSiteReady.
  ///
  /// In en, this message translates to:
  /// **'Now just upload the files on the site.'**
  String get suriSiteReady;

  /// No description provided for @siteStepSaveFiles.
  ///
  /// In en, this message translates to:
  /// **'1. Save the files'**
  String get siteStepSaveFiles;

  /// No description provided for @siteStepUpload.
  ///
  /// In en, this message translates to:
  /// **'2. Upload them on the importer'**
  String get siteStepUpload;

  /// No description provided for @siteStepUploadHint.
  ///
  /// In en, this message translates to:
  /// **'Sign in, then pick the anime file under Anime and the manga file under Manga.'**
  String get siteStepUploadHint;

  /// No description provided for @siteFileAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime XML'**
  String get siteFileAnime;

  /// No description provided for @siteFileManga.
  ///
  /// In en, this message translates to:
  /// **'Manga XML'**
  String get siteFileManga;

  /// No description provided for @siteFileEntries.
  ///
  /// In en, this message translates to:
  /// **'{count} entries'**
  String siteFileEntries(int count);

  /// No description provided for @xmlSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get xmlSaved;

  /// No description provided for @favoritesNewSelected.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} new'**
  String favoritesNewSelected(int selected, int total);

  /// No description provided for @favoritesNoneNew.
  ///
  /// In en, this message translates to:
  /// **'None new'**
  String get favoritesNoneNew;

  /// No description provided for @suriAdviceApi.
  ///
  /// In en, this message translates to:
  /// **'{count} items: small enough to import right here.'**
  String suriAdviceApi(int count);

  /// No description provided for @suriAdviceXmlSite.
  ///
  /// In en, this message translates to:
  /// **'{count} items! Upload this file on the AniList site: it all goes in at once.'**
  String suriAdviceXmlSite(int count);

  /// No description provided for @suriAdviceNoList.
  ///
  /// In en, this message translates to:
  /// **'No public list here, but I can bring your favorites.'**
  String get suriAdviceNoList;

  /// No description provided for @malSiteOpenImporter.
  ///
  /// In en, this message translates to:
  /// **'Open AniList importer'**
  String get malSiteOpenImporter;

  /// No description provided for @malXmlSaved.
  ///
  /// In en, this message translates to:
  /// **'XML saved. Upload it on the AniList site.'**
  String get malXmlSaved;

  /// No description provided for @malXmlSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the XML file.'**
  String get malXmlSaveFailed;

  /// No description provided for @importAnimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Anime: {count}'**
  String importAnimeLabel(int count);

  /// No description provided for @importMangaLabel.
  ///
  /// In en, this message translates to:
  /// **'Manga: {count}'**
  String importMangaLabel(int count);

  /// No description provided for @importMalUser.
  ///
  /// In en, this message translates to:
  /// **'MAL: {username}'**
  String importMalUser(String username);

  /// No description provided for @imported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get imported;

  /// No description provided for @skipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get skipped;

  /// No description provided for @noMatch.
  ///
  /// In en, this message translates to:
  /// **'No match'**
  String get noMatch;

  /// No description provided for @failures.
  ///
  /// In en, this message translates to:
  /// **'Failures'**
  String get failures;

  /// No description provided for @importCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import cancelled'**
  String get importCancelled;

  /// No description provided for @importInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Import interrupted'**
  String get importInterrupted;

  /// No description provided for @importFinished.
  ///
  /// In en, this message translates to:
  /// **'Import complete'**
  String get importFinished;

  /// No description provided for @lists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get lists;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @detailsCount.
  ///
  /// In en, this message translates to:
  /// **'Details ({count})'**
  String detailsCount(int count);

  /// No description provided for @importNoMatchItem.
  ///
  /// In en, this message translates to:
  /// **'• No match: {name}'**
  String importNoMatchItem(String name);

  /// No description provided for @importFailedItem.
  ///
  /// In en, this message translates to:
  /// **'• Failed: {name}'**
  String importFailedItem(String name);

  /// No description provided for @newImport.
  ///
  /// In en, this message translates to:
  /// **'New import'**
  String get newImport;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @favoriteAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'{label} • Already saved'**
  String favoriteAlreadySaved(String label);

  /// No description provided for @favoriteNoMatch.
  ///
  /// In en, this message translates to:
  /// **'{label} • No match'**
  String favoriteNoMatch(String label);

  /// No description provided for @anime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get anime;

  /// No description provided for @manga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get manga;

  /// No description provided for @characters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get characters;

  /// No description provided for @studios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get studios;

  /// No description provided for @noRecentActivities.
  ///
  /// In en, this message translates to:
  /// **'No recent activities'**
  String get noRecentActivities;

  /// No description provided for @noPublicActivityInFilter.
  ///
  /// In en, this message translates to:
  /// **'No public activity in this filter.'**
  String get noPublicActivityInFilter;

  /// No description provided for @noAnimeStats.
  ///
  /// In en, this message translates to:
  /// **'No anime stats'**
  String get noAnimeStats;

  /// No description provided for @noMangaStats.
  ///
  /// In en, this message translates to:
  /// **'No manga stats'**
  String get noMangaStats;

  /// No description provided for @noAnimeStatsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add anime to your list to see your stats.'**
  String get noAnimeStatsMessage;

  /// No description provided for @noMangaStatsMessage.
  ///
  /// In en, this message translates to:
  /// **'Add manga to your list to see your stats.'**
  String get noMangaStatsMessage;

  /// No description provided for @malImportSynced.
  ///
  /// In en, this message translates to:
  /// **'MAL import synced!'**
  String get malImportSynced;

  /// No description provided for @couldNotOpenBrowser.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open in the browser.'**
  String get couldNotOpenBrowser;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @profileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the profile'**
  String get profileLoadError;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @importFromMalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lists, dates, favorites and XML'**
  String get importFromMalSubtitle;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About {appName}'**
  String aboutApp(String appName);

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @leaveGuestMode.
  ///
  /// In en, this message translates to:
  /// **'Leave guest mode'**
  String get leaveGuestMode;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Guest Mode'**
  String get guestMode;

  /// No description provided for @dynamicCoverColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color from cover'**
  String get dynamicCoverColor;

  /// No description provided for @dynamicCoverColorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adapts the anime screen colors to its cover'**
  String get dynamicCoverColorSubtitle;

  /// No description provided for @unofficialClient.
  ///
  /// In en, this message translates to:
  /// **'Unofficial AniList client.'**
  String get unofficialClient;

  /// No description provided for @openAniListInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open AniList in the browser'**
  String get openAniListInBrowser;

  /// No description provided for @connectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'@{username}\'s connections'**
  String connectionsTitle(String username);

  /// No description provided for @followersCount.
  ///
  /// In en, this message translates to:
  /// **'Followers ({count})'**
  String followersCount(int count);

  /// No description provided for @followingCount.
  ///
  /// In en, this message translates to:
  /// **'Following ({count})'**
  String followingCount(int count);

  /// No description provided for @profileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found'**
  String get profileNotFound;

  /// No description provided for @monthJanShort.
  ///
  /// In en, this message translates to:
  /// **'Jan'**
  String get monthJanShort;

  /// No description provided for @monthFebShort.
  ///
  /// In en, this message translates to:
  /// **'Feb'**
  String get monthFebShort;

  /// No description provided for @monthMarShort.
  ///
  /// In en, this message translates to:
  /// **'Mar'**
  String get monthMarShort;

  /// No description provided for @monthAprShort.
  ///
  /// In en, this message translates to:
  /// **'Apr'**
  String get monthAprShort;

  /// No description provided for @monthMayShort.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get monthMayShort;

  /// No description provided for @monthJunShort.
  ///
  /// In en, this message translates to:
  /// **'Jun'**
  String get monthJunShort;

  /// No description provided for @monthJulShort.
  ///
  /// In en, this message translates to:
  /// **'Jul'**
  String get monthJulShort;

  /// No description provided for @monthAugShort.
  ///
  /// In en, this message translates to:
  /// **'Aug'**
  String get monthAugShort;

  /// No description provided for @monthSepShort.
  ///
  /// In en, this message translates to:
  /// **'Sep'**
  String get monthSepShort;

  /// No description provided for @monthOctShort.
  ///
  /// In en, this message translates to:
  /// **'Oct'**
  String get monthOctShort;

  /// No description provided for @monthNovShort.
  ///
  /// In en, this message translates to:
  /// **'Nov'**
  String get monthNovShort;

  /// No description provided for @monthDecShort.
  ///
  /// In en, this message translates to:
  /// **'Dec'**
  String get monthDecShort;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @noActivity.
  ///
  /// In en, this message translates to:
  /// **'no activity'**
  String get noActivity;

  /// No description provided for @oneActivity.
  ///
  /// In en, this message translates to:
  /// **'1 activity'**
  String get oneActivity;

  /// No description provided for @activitiesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} activities'**
  String activitiesCount(int count);

  /// No description provided for @activityHistory.
  ///
  /// In en, this message translates to:
  /// **'Activity History'**
  String get activityHistory;

  /// No description provided for @recentActionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recent actions'**
  String recentActionsCount(int count);

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'Less'**
  String get less;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @common.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get common;

  /// No description provided for @topGenres.
  ///
  /// In en, this message translates to:
  /// **'Top Genres'**
  String get topGenres;

  /// No description provided for @viewStats.
  ///
  /// In en, this message translates to:
  /// **'View stats'**
  String get viewStats;

  /// No description provided for @guest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest;

  /// No description provided for @profileGuestMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to see your profile and stats and sync your lists.'**
  String get profileGuestMessage;

  /// No description provided for @followsYou.
  ///
  /// In en, this message translates to:
  /// **'Follows you'**
  String get followsYou;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockUser;

  /// No description provided for @blocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get blocked;

  /// No description provided for @blockUserQuestion.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String blockUserQuestion(String name);

  /// No description provided for @unblockUserQuestion.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String unblockUserQuestion(String name);

  /// No description provided for @blockOnSiteExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is done on AniList\'s site, while signed in there: on their profile, tap the small arrow at the top left of the banner.'**
  String get blockOnSiteExplanation;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @reportPostQuestion.
  ///
  /// In en, this message translates to:
  /// **'Report this post?'**
  String get reportPostQuestion;

  /// No description provided for @reportOnSiteExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is done on AniList\'s site, while signed in there: tap the text of the post, then the exclamation mark (!) that appears on it. AniList\'s moderators read the report.'**
  String get reportOnSiteExplanation;

  /// No description provided for @sinceYear.
  ///
  /// In en, this message translates to:
  /// **'Since {year}'**
  String sinceYear(int year);

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @readFullBio.
  ///
  /// In en, this message translates to:
  /// **'Read full bio'**
  String get readFullBio;

  /// No description provided for @noStatsYet.
  ///
  /// In en, this message translates to:
  /// **'No stats recorded yet.'**
  String get noStatsYet;

  /// No description provided for @titlesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{title} other{titles}}'**
  String titlesUnit(int count);

  /// No description provided for @chaptersUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{chapter} other{chapters}}'**
  String chaptersUnit(int count);

  /// No description provided for @titlesLower.
  ///
  /// In en, this message translates to:
  /// **'titles'**
  String get titlesLower;

  /// No description provided for @daysWithEpisodes.
  ///
  /// In en, this message translates to:
  /// **'days ({count} eps)'**
  String daysWithEpisodes(String count);

  /// No description provided for @chaptersWithVolumes.
  ///
  /// In en, this message translates to:
  /// **'ch. ({count} vols)'**
  String chaptersWithVolumes(String count);

  /// No description provided for @meanScoreLower.
  ///
  /// In en, this message translates to:
  /// **'mean score'**
  String get meanScoreLower;

  /// No description provided for @friendScore.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s score'**
  String get friendScore;

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @listLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the list'**
  String get listLoadError;

  /// No description provided for @emptyList.
  ///
  /// In en, this message translates to:
  /// **'Empty list'**
  String get emptyList;

  /// No description provided for @noTitlesMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No titles match the current filters.'**
  String get noTitlesMatchFilters;

  /// No description provided for @noTitlesInStatus.
  ///
  /// In en, this message translates to:
  /// **'No titles in this status.'**
  String get noTitlesInStatus;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @removeFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove {filter}'**
  String removeFilter(String filter);

  /// No description provided for @formats.
  ///
  /// In en, this message translates to:
  /// **'Formats'**
  String get formats;

  /// No description provided for @iLikedMore.
  ///
  /// In en, this message translates to:
  /// **'I liked more'**
  String get iLikedMore;

  /// No description provided for @mostLikedMore.
  ///
  /// In en, this message translates to:
  /// **'Most liked more'**
  String get mostLikedMore;

  /// No description provided for @youScore.
  ///
  /// In en, this message translates to:
  /// **'You {score}'**
  String youScore(String score);

  /// No description provided for @avgScore.
  ///
  /// In en, this message translates to:
  /// **'Avg {score}'**
  String avgScore(String score);

  /// No description provided for @releaseYears.
  ///
  /// In en, this message translates to:
  /// **'Release Years'**
  String get releaseYears;

  /// No description provided for @meanScore.
  ///
  /// In en, this message translates to:
  /// **'Mean score'**
  String get meanScore;

  /// No description provided for @scoreDistribution.
  ///
  /// In en, this message translates to:
  /// **'Score Distribution'**
  String get scoreDistribution;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @titlesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title} other{{count} titles}}'**
  String titlesCount(int count);

  /// No description provided for @daysWatched.
  ///
  /// In en, this message translates to:
  /// **'{count} days watched'**
  String daysWatched(String count);

  /// No description provided for @chaptersRead.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters read'**
  String chaptersRead(String count);

  /// No description provided for @hoursAndEpisodes.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours • {episodes} episodes'**
  String hoursAndEpisodes(String hours, String episodes);

  /// No description provided for @volumesCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} volumes completed'**
  String volumesCompleted(String count);

  /// No description provided for @meanPerAnime.
  ///
  /// In en, this message translates to:
  /// **'Mean / anime'**
  String get meanPerAnime;

  /// No description provided for @meanPerManga.
  ///
  /// In en, this message translates to:
  /// **'Mean / manga'**
  String get meanPerManga;

  /// No description provided for @listStatus.
  ///
  /// In en, this message translates to:
  /// **'List Status'**
  String get listStatus;

  /// No description provided for @chapters.
  ///
  /// In en, this message translates to:
  /// **'Chapters'**
  String get chapters;

  /// No description provided for @showMoreCount.
  ///
  /// In en, this message translates to:
  /// **'Show more (+{count})'**
  String showMoreCount(int count);

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved: {title}'**
  String savedTitle(String title);

  /// No description provided for @removeFromListQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove from list?'**
  String get removeFromListQuestion;

  /// No description provided for @removeFromListConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from your AniList list?'**
  String removeFromListConfirm(String title);

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removedFromList.
  ///
  /// In en, this message translates to:
  /// **'Removed from your list.'**
  String get removedFromList;

  /// No description provided for @episodesWatched.
  ///
  /// In en, this message translates to:
  /// **'Episodes watched'**
  String get episodesWatched;

  /// No description provided for @chaptersReadLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapters read'**
  String get chaptersReadLabel;

  /// No description provided for @setEpisode.
  ///
  /// In en, this message translates to:
  /// **'Set episode'**
  String get setEpisode;

  /// No description provided for @setChapter.
  ///
  /// In en, this message translates to:
  /// **'Set chapter'**
  String get setChapter;

  /// No description provided for @volumesRead.
  ///
  /// In en, this message translates to:
  /// **'Volumes read'**
  String get volumesRead;

  /// No description provided for @setVolume.
  ///
  /// In en, this message translates to:
  /// **'Set volume'**
  String get setVolume;

  /// No description provided for @rewatches.
  ///
  /// In en, this message translates to:
  /// **'Rewatches'**
  String get rewatches;

  /// No description provided for @rereads.
  ///
  /// In en, this message translates to:
  /// **'Rereads'**
  String get rereads;

  /// No description provided for @personalNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Personal notes (optional)'**
  String get personalNotesHint;

  /// No description provided for @privateEntry.
  ///
  /// In en, this message translates to:
  /// **'Private entry (hidden from the feed)'**
  String get privateEntry;

  /// No description provided for @removeFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get removeFromList;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @ascending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get ascending;

  /// No description provided for @descending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get descending;

  /// No description provided for @showTitlesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 title} other{Show {count} titles}}'**
  String showTitlesCount(int count);

  /// No description provided for @movedTo.
  ///
  /// In en, this message translates to:
  /// **'{title} moved to {status}.'**
  String movedTo(String title, String status);

  /// No description provided for @finishedLeftTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title already finished} other{{count} titles already finished}}'**
  String finishedLeftTitle(int count);

  /// No description provided for @finishedLeftMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It\'s still in {status}} other{They\'re still in {status}}}'**
  String finishedLeftMessage(int count, String status);

  /// No description provided for @finishedLeftAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Mark as completed}}'**
  String finishedLeftAction(int count);

  /// No description provided for @finishedLeftSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Already finished'**
  String get finishedLeftSheetTitle;

  /// No description provided for @finishedLeftSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to leave any of them in {status}.'**
  String finishedLeftSheetHint(String status);

  /// No description provided for @finishedLeftSheetNote.
  ///
  /// In en, this message translates to:
  /// **'The finish date stays empty: nothing will count as finished today.'**
  String get finishedLeftSheetNote;

  /// No description provided for @finishedLeftConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Mark 1 as completed} other{Mark {count} as completed}}'**
  String finishedLeftConfirm(int count);

  /// No description provided for @pickAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one'**
  String get pickAtLeastOne;

  /// No description provided for @pickAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get pickAll;

  /// No description provided for @pickNone.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get pickNone;

  /// No description provided for @titlesMovedTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title moved to {status}.} other{{count} titles moved to {status}.}}'**
  String titlesMovedTo(int count, String status);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @nothingFoundFor.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for \"{query}\".'**
  String nothingFoundFor(String query);

  /// No description provided for @viewAnimePage.
  ///
  /// In en, this message translates to:
  /// **'View anime page'**
  String get viewAnimePage;

  /// No description provided for @viewMangaPage.
  ///
  /// In en, this message translates to:
  /// **'View manga page'**
  String get viewMangaPage;

  /// No description provided for @releasing.
  ///
  /// In en, this message translates to:
  /// **'Releasing'**
  String get releasing;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @hiatus.
  ///
  /// In en, this message translates to:
  /// **'Hiatus'**
  String get hiatus;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @volumesSuffix.
  ///
  /// In en, this message translates to:
  /// **' • {count} vol'**
  String volumesSuffix(int count);

  /// No description provided for @premieresSoon.
  ///
  /// In en, this message translates to:
  /// **'Premieres soon'**
  String get premieresSoon;

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter a value.'**
  String get enterValue;

  /// No description provided for @invalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid number.'**
  String get invalidNumber;

  /// No description provided for @maxAllowed.
  ///
  /// In en, this message translates to:
  /// **'Maximum allowed: {max}.'**
  String maxAllowed(int max);

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @notificationPreferencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification Preferences'**
  String get notificationPreferencesTitle;

  /// No description provided for @preferencesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load preferences'**
  String get preferencesLoadError;

  /// No description provided for @animeAndMangaHeader.
  ///
  /// In en, this message translates to:
  /// **'ANIME & MANGA'**
  String get animeAndMangaHeader;

  /// No description provided for @notifNewEpisodes.
  ///
  /// In en, this message translates to:
  /// **'New episodes airing'**
  String get notifNewEpisodes;

  /// No description provided for @notifNewEpisodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify when an anime from your list airs an episode'**
  String get notifNewEpisodesSubtitle;

  /// No description provided for @notifRelated.
  ///
  /// In en, this message translates to:
  /// **'New seasons and related'**
  String get notifRelated;

  /// No description provided for @notifRelatedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify when a sequel, movie or OVA of something on your list is announced'**
  String get notifRelatedSubtitle;

  /// No description provided for @notifReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies to your activities'**
  String get notifReplies;

  /// No description provided for @notifSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Activities you follow'**
  String get notifSubscribed;

  /// No description provided for @notifSubscribedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Activities with the bell on in the Feed'**
  String get notifSubscribedSubtitle;

  /// No description provided for @notifLikes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get notifLikes;

  /// No description provided for @notifMentions.
  ///
  /// In en, this message translates to:
  /// **'Mentions (@you)'**
  String get notifMentions;

  /// No description provided for @notifNewFollowers.
  ///
  /// In en, this message translates to:
  /// **'New followers'**
  String get notifNewFollowers;

  /// No description provided for @allNotificationsRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get allNotificationsRead;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @notificationPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get notificationPreferences;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load notifications'**
  String get notificationsLoadError;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'New episodes, replies, likes and followers will show up here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @retryShort.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryShort;

  /// No description provided for @timeAgoNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get timeAgoNow;

  /// No description provided for @errorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'AniList rate limit reached. Wait {seconds}s.'**
  String errorRateLimited(int seconds);

  /// No description provided for @rateLimitWaiting.
  ///
  /// In en, this message translates to:
  /// **'AniList limits requests per minute. Resuming in {seconds}s…'**
  String rateLimitWaiting(int seconds);

  /// No description provided for @offlineShowingSaved.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing saved data.'**
  String get offlineShowingSaved;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'AniList took too long to respond. Try again.'**
  String get errorTimeout;

  /// No description provided for @errorUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to AniList right now.'**
  String get errorUnreachable;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired or invalid token. Sign in again from Settings.'**
  String get errorSessionExpired;

  /// No description provided for @errorUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'Unexpected server response (HTTP {status}).'**
  String errorUnexpectedResponse(int status);

  /// No description provided for @errorHttp.
  ///
  /// In en, this message translates to:
  /// **'HTTP error {status} while contacting AniList.'**
  String errorHttp(int status);

  /// No description provided for @errorEmptyData.
  ///
  /// In en, this message translates to:
  /// **'AniList returned empty data.'**
  String get errorEmptyData;

  /// No description provided for @errorApi.
  ///
  /// In en, this message translates to:
  /// **'AniList API error: {detail}'**
  String errorApi(String detail);

  /// No description provided for @errorApiGeneric.
  ///
  /// In en, this message translates to:
  /// **'AniList API error.'**
  String get errorApiGeneric;

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Verify your AniList account email to post statuses.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorPostingTooFast.
  ///
  /// In en, this message translates to:
  /// **'Wait a bit before posting another status.'**
  String get errorPostingTooFast;

  /// No description provided for @errorSecureStorage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t store your credentials securely on this device.'**
  String get errorSecureStorage;

  /// No description provided for @errorSignOut.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out securely.'**
  String get errorSignOut;

  /// No description provided for @errorInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'Paste a valid AniList token.'**
  String get errorInvalidToken;

  /// No description provided for @errorTokenAuth.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t authenticate this token.'**
  String get errorTokenAuth;

  /// No description provided for @errorInvalidAccount.
  ///
  /// In en, this message translates to:
  /// **'Invalid AniList account.'**
  String get errorInvalidAccount;

  /// No description provided for @errorSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to continue.'**
  String get errorSignInRequired;

  /// No description provided for @errorAuthBrowser.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the browser to sign in.'**
  String get errorAuthBrowser;

  /// No description provided for @errorAuthInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'Invalid authentication response from AniList.'**
  String get errorAuthInvalidResponse;

  /// No description provided for @errorAuthDenied.
  ///
  /// In en, this message translates to:
  /// **'Sign-in cancelled or denied: {reason}'**
  String errorAuthDenied(String reason);

  /// No description provided for @errorSaveEntry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the entry to AniList.'**
  String get errorSaveEntry;

  /// No description provided for @errorEntryChanged.
  ///
  /// In en, this message translates to:
  /// **'This title has changed on your list. Check what it has now, then save again.'**
  String get errorEntryChanged;

  /// No description provided for @errorRemoveEntry.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove this title.'**
  String get errorRemoveEntry;

  /// No description provided for @errorMediaNotFound.
  ///
  /// In en, this message translates to:
  /// **'Title not found on AniList.'**
  String get errorMediaNotFound;

  /// No description provided for @errorRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Unexpected failure while contacting AniList.'**
  String get errorRequestFailed;

  /// No description provided for @errorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'User \"{username}\" not found.'**
  String errorUserNotFound(String username);

  /// No description provided for @errorFollow.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update follow.'**
  String get errorFollow;

  /// No description provided for @errorStatusEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something before posting.'**
  String get errorStatusEmpty;

  /// No description provided for @errorStatusTooShort.
  ///
  /// In en, this message translates to:
  /// **'The status needs at least {min} characters.'**
  String errorStatusTooShort(String min);

  /// No description provided for @errorStatusPost.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post the status.'**
  String get errorStatusPost;

  /// No description provided for @errorDeleteActivity.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the activity.'**
  String get errorDeleteActivity;

  /// No description provided for @errorLikeActivity.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t like the activity.'**
  String get errorLikeActivity;

  /// No description provided for @errorSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the activity subscription.'**
  String get errorSubscribe;

  /// No description provided for @errorReplyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Type a comment before sending.'**
  String get errorReplyEmpty;

  /// No description provided for @errorReplyPost.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t post the comment.'**
  String get errorReplyPost;

  /// No description provided for @errorDeleteReply.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the comment.'**
  String get errorDeleteReply;

  /// No description provided for @errorLikeReply.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t like the comment.'**
  String get errorLikeReply;

  /// No description provided for @errorCharacterNotFound.
  ///
  /// In en, this message translates to:
  /// **'Character not found.'**
  String get errorCharacterNotFound;

  /// No description provided for @errorStaffNotFound.
  ///
  /// In en, this message translates to:
  /// **'Person not found.'**
  String get errorStaffNotFound;

  /// No description provided for @errorUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get errorUnexpected;

  /// No description provided for @malErrorEmptyXml.
  ///
  /// In en, this message translates to:
  /// **'Empty XML file.'**
  String get malErrorEmptyXml;

  /// No description provided for @malErrorGzip.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t decompress the .xml.gz file.'**
  String get malErrorGzip;

  /// No description provided for @malErrorInvalidXml.
  ///
  /// In en, this message translates to:
  /// **'Invalid XML file. Pick an official MyAnimeList export.'**
  String get malErrorInvalidXml;

  /// No description provided for @malErrorUnrecognizedXml.
  ///
  /// In en, this message translates to:
  /// **'XML format not recognized as a MyAnimeList export.'**
  String get malErrorUnrecognizedXml;

  /// No description provided for @malErrorNoXmlEntries.
  ///
  /// In en, this message translates to:
  /// **'No anime or manga entries found in the XML file.'**
  String get malErrorNoXmlEntries;

  /// No description provided for @malErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection while reaching MyAnimeList.'**
  String get malErrorOffline;

  /// No description provided for @malErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList took too long to respond.'**
  String get malErrorTimeout;

  /// No description provided for @malErrorPrivateOrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Private list or user not found on MyAnimeList.'**
  String get malErrorPrivateOrNotFound;

  /// No description provided for @malErrorPrivateList.
  ///
  /// In en, this message translates to:
  /// **'Private or invalid list on MyAnimeList.'**
  String get malErrorPrivateList;

  /// No description provided for @malErrorProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Profile not found on MyAnimeList.'**
  String get malErrorProfileNotFound;

  /// No description provided for @malErrorRateLimited.
  ///
  /// In en, this message translates to:
  /// **'MyAnimeList rate limit reached. Try again in a moment.'**
  String get malErrorRateLimited;

  /// No description provided for @malErrorHttp.
  ///
  /// In en, this message translates to:
  /// **'HTTP error {status} while fetching the MyAnimeList list.'**
  String malErrorHttp(int status);

  /// No description provided for @malErrorUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from MyAnimeList.'**
  String get malErrorUnexpectedResponse;

  /// No description provided for @malErrorFavoritesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Favorites unavailable or profile not found.'**
  String get malErrorFavoritesUnavailable;

  /// No description provided for @malErrorFavoritesHttp.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load MyAnimeList favorites (HTTP {status}).'**
  String malErrorFavoritesHttp(int status);

  /// No description provided for @malErrorInvalidUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid MyAnimeList user or link.'**
  String get malErrorInvalidUsername;

  /// No description provided for @malErrorNothingAccessible.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t access the lists or favorites of \"{username}\".'**
  String malErrorNothingAccessible(String username);

  /// No description provided for @malErrorNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Select at least one item to import.'**
  String get malErrorNothingSelected;

  /// No description provided for @mediaTypeAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get mediaTypeAnime;

  /// No description provided for @mediaTypeManga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get mediaTypeManga;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get seasonSpring;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get seasonFall;

  /// No description provided for @airingNow.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get airingNow;

  /// No description provided for @roleMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get roleMain;

  /// No description provided for @roleSupporting.
  ///
  /// In en, this message translates to:
  /// **'Supporting'**
  String get roleSupporting;

  /// No description provided for @roleBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get roleBackground;

  /// No description provided for @relationSequel.
  ///
  /// In en, this message translates to:
  /// **'Sequel'**
  String get relationSequel;

  /// No description provided for @relationPrequel.
  ///
  /// In en, this message translates to:
  /// **'Prequel'**
  String get relationPrequel;

  /// No description provided for @relationAdaptation.
  ///
  /// In en, this message translates to:
  /// **'Adaptation'**
  String get relationAdaptation;

  /// No description provided for @relationSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get relationSource;

  /// No description provided for @relationSideStory.
  ///
  /// In en, this message translates to:
  /// **'Side Story'**
  String get relationSideStory;

  /// No description provided for @relationSpinOff.
  ///
  /// In en, this message translates to:
  /// **'Spin-off'**
  String get relationSpinOff;

  /// No description provided for @relationAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative'**
  String get relationAlternative;

  /// No description provided for @relationParent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get relationParent;

  /// No description provided for @relationSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get relationSummary;

  /// No description provided for @relationCharacter.
  ///
  /// In en, this message translates to:
  /// **'Character'**
  String get relationCharacter;

  /// No description provided for @relationOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationOther;

  /// No description provided for @relationCompilation.
  ///
  /// In en, this message translates to:
  /// **'Compilation'**
  String get relationCompilation;

  /// No description provided for @relationContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get relationContains;

  /// No description provided for @unitEpisodeShort.
  ///
  /// In en, this message translates to:
  /// **'ep'**
  String get unitEpisodeShort;

  /// No description provided for @unitChapterShort.
  ///
  /// In en, this message translates to:
  /// **'ch'**
  String get unitChapterShort;

  /// No description provided for @noSynopsis.
  ///
  /// In en, this message translates to:
  /// **'No synopsis available.'**
  String get noSynopsis;

  /// No description provided for @formatTvShort.
  ///
  /// In en, this message translates to:
  /// **'TV Short'**
  String get formatTvShort;

  /// No description provided for @formatMovie.
  ///
  /// In en, this message translates to:
  /// **'Movie'**
  String get formatMovie;

  /// No description provided for @formatSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special'**
  String get formatSpecial;

  /// No description provided for @formatMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get formatMusic;

  /// No description provided for @formatNovel.
  ///
  /// In en, this message translates to:
  /// **'Light Novel'**
  String get formatNovel;

  /// No description provided for @formatOneShot.
  ///
  /// In en, this message translates to:
  /// **'One-shot'**
  String get formatOneShot;

  /// No description provided for @sourceOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get sourceOriginal;

  /// No description provided for @sourceWebNovel.
  ///
  /// In en, this message translates to:
  /// **'Web Novel'**
  String get sourceWebNovel;

  /// No description provided for @sourceVisualNovel.
  ///
  /// In en, this message translates to:
  /// **'Visual Novel'**
  String get sourceVisualNovel;

  /// No description provided for @sourceGame.
  ///
  /// In en, this message translates to:
  /// **'Game'**
  String get sourceGame;

  /// No description provided for @sourceNovel.
  ///
  /// In en, this message translates to:
  /// **'Novel'**
  String get sourceNovel;

  /// No description provided for @sourceComic.
  ///
  /// In en, this message translates to:
  /// **'Comic'**
  String get sourceComic;

  /// No description provided for @sourceDoujinshi.
  ///
  /// In en, this message translates to:
  /// **'Doujinshi'**
  String get sourceDoujinshi;

  /// No description provided for @sourceLiveAction.
  ///
  /// In en, this message translates to:
  /// **'Live Action'**
  String get sourceLiveAction;

  /// No description provided for @sourceMultimedia.
  ///
  /// In en, this message translates to:
  /// **'Multimedia'**
  String get sourceMultimedia;

  /// No description provided for @sourcePictureBook.
  ///
  /// In en, this message translates to:
  /// **'Picture Book'**
  String get sourcePictureBook;

  /// No description provided for @sourceGameVn.
  ///
  /// In en, this message translates to:
  /// **'Game / VN'**
  String get sourceGameVn;

  /// No description provided for @otherPlural.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherPlural;

  /// No description provided for @mediaStatusFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get mediaStatusFinished;

  /// No description provided for @mediaStatusReleasing.
  ///
  /// In en, this message translates to:
  /// **'Releasing'**
  String get mediaStatusReleasing;

  /// No description provided for @mediaStatusNotYetReleased.
  ///
  /// In en, this message translates to:
  /// **'Not Yet Released'**
  String get mediaStatusNotYetReleased;

  /// No description provided for @mediaStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get mediaStatusCancelled;

  /// No description provided for @mediaStatusHiatus.
  ///
  /// In en, this message translates to:
  /// **'On Hiatus'**
  String get mediaStatusHiatus;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @listStatusWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get listStatusWatching;

  /// No description provided for @listStatusReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get listStatusReading;

  /// No description provided for @listStatusPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get listStatusPlanning;

  /// No description provided for @listStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get listStatusCompleted;

  /// No description provided for @listStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get listStatusPaused;

  /// No description provided for @listStatusDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get listStatusDropped;

  /// No description provided for @listStatusRewatching.
  ///
  /// In en, this message translates to:
  /// **'Rewatching'**
  String get listStatusRewatching;

  /// No description provided for @listStatusRereading.
  ///
  /// In en, this message translates to:
  /// **'Rereading'**
  String get listStatusRereading;

  /// No description provided for @sortRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get sortRecommended;

  /// No description provided for @sortCompletion.
  ///
  /// In en, this message translates to:
  /// **'Finished on'**
  String get sortCompletion;

  /// No description provided for @sortRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get sortRemaining;

  /// No description provided for @onThisDeviceHeader.
  ///
  /// In en, this message translates to:
  /// **'ON THIS DEVICE'**
  String get onThisDeviceHeader;

  /// No description provided for @aniListAccountHeader.
  ///
  /// In en, this message translates to:
  /// **'YOUR ANILIST ACCOUNT'**
  String get aniListAccountHeader;

  /// No description provided for @dataHeader.
  ///
  /// In en, this message translates to:
  /// **'DATA'**
  String get dataHeader;

  /// No description provided for @aboutHeader.
  ///
  /// In en, this message translates to:
  /// **'ABOUT'**
  String get aboutHeader;

  /// No description provided for @orderHeader.
  ///
  /// In en, this message translates to:
  /// **'ORDER'**
  String get orderHeader;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @defaultOrderAppValue.
  ///
  /// In en, this message translates to:
  /// **'App default'**
  String get defaultOrderAppValue;

  /// No description provided for @defaultOrderCustomValue.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get defaultOrderCustomValue;

  /// No description provided for @scoresHeader.
  ///
  /// In en, this message translates to:
  /// **'SCORES'**
  String get scoresHeader;

  /// No description provided for @scoringSystem.
  ///
  /// In en, this message translates to:
  /// **'Scoring system'**
  String get scoringSystem;

  /// No description provided for @scoreFormat100.
  ///
  /// In en, this message translates to:
  /// **'100 points (75/100)'**
  String get scoreFormat100;

  /// No description provided for @scoreFormat10Decimal.
  ///
  /// In en, this message translates to:
  /// **'10 points, decimal (7.5/10)'**
  String get scoreFormat10Decimal;

  /// No description provided for @scoreFormat10.
  ///
  /// In en, this message translates to:
  /// **'10 points (7/10)'**
  String get scoreFormat10;

  /// No description provided for @scoreFormat5.
  ///
  /// In en, this message translates to:
  /// **'5 stars'**
  String get scoreFormat5;

  /// No description provided for @scoreFormat3.
  ///
  /// In en, this message translates to:
  /// **'3 smileys'**
  String get scoreFormat3;

  /// No description provided for @savedInAniListNote.
  ///
  /// In en, this message translates to:
  /// **'Saved in your account; it also applies on the AniList site.'**
  String get savedInAniListNote;

  /// No description provided for @animeMangaSettings.
  ///
  /// In en, this message translates to:
  /// **'Anime & manga'**
  String get animeMangaSettings;

  /// No description provided for @titlesHeader.
  ///
  /// In en, this message translates to:
  /// **'TITLES'**
  String get titlesHeader;

  /// No description provided for @titleLanguage.
  ///
  /// In en, this message translates to:
  /// **'Title language'**
  String get titleLanguage;

  /// No description provided for @titleLanguageRomaji.
  ///
  /// In en, this message translates to:
  /// **'Romaji (Shingeki no Kyojin)'**
  String get titleLanguageRomaji;

  /// No description provided for @titleLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English (Attack on Titan)'**
  String get titleLanguageEnglish;

  /// No description provided for @titleLanguageNative.
  ///
  /// In en, this message translates to:
  /// **'Native (進撃の巨人)'**
  String get titleLanguageNative;

  /// No description provided for @staffNames.
  ///
  /// In en, this message translates to:
  /// **'Names of people'**
  String get staffNames;

  /// No description provided for @staffNameRomajiWestern.
  ///
  /// In en, this message translates to:
  /// **'Given name first (Eren Yeager)'**
  String get staffNameRomajiWestern;

  /// No description provided for @staffNameRomaji.
  ///
  /// In en, this message translates to:
  /// **'Family name first (Yeager Eren)'**
  String get staffNameRomaji;

  /// No description provided for @staffNameNative.
  ///
  /// In en, this message translates to:
  /// **'Native (エレン・イェーガー)'**
  String get staffNameNative;

  /// No description provided for @contentHeader.
  ///
  /// In en, this message translates to:
  /// **'CONTENT'**
  String get contentHeader;

  /// No description provided for @adultContent.
  ///
  /// In en, this message translates to:
  /// **'Adult content'**
  String get adultContent;

  /// No description provided for @adultContentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shows 18+ titles across the app. Your own lists always include them'**
  String get adultContentSubtitle;

  /// No description provided for @advancedScoring.
  ///
  /// In en, this message translates to:
  /// **'Advanced scoring'**
  String get advancedScoring;

  /// No description provided for @advancedScoringSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A score per category; the overall one is their average'**
  String get advancedScoringSubtitle;

  /// No description provided for @advancedScoringUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not available with stars or smileys'**
  String get advancedScoringUnsupported;

  /// No description provided for @scoringCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get scoringCategories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get categoryName;

  /// No description provided for @removeCategory.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeCategory(String name);

  /// No description provided for @scoreByCategory.
  ///
  /// In en, this message translates to:
  /// **'SCORE BY CATEGORY'**
  String get scoreByCategory;

  /// No description provided for @categoriesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}}'**
  String categoriesCount(int count);

  /// No description provided for @savedOnDeviceNote.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device.'**
  String get savedOnDeviceNote;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scores, list, bottom bar'**
  String get appearanceSubtitle;

  /// No description provided for @notificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Episodes, seasons, social'**
  String get notificationsSubtitle;

  /// No description provided for @listsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scoring system, order'**
  String get listsSubtitle;

  /// No description provided for @animeMangaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Title language, names, etc.'**
  String get animeMangaSubtitle;

  /// No description provided for @listsSettings.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get listsSettings;

  /// No description provided for @defaultOrder.
  ///
  /// In en, this message translates to:
  /// **'Default order'**
  String get defaultOrder;

  /// No description provided for @sortUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get sortUpdated;

  /// No description provided for @sortYourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score'**
  String get sortYourScore;

  /// No description provided for @sortScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get sortScore;

  /// No description provided for @sortAniListScore.
  ///
  /// In en, this message translates to:
  /// **'AniList score'**
  String get sortAniListScore;

  /// No description provided for @sortTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get sortTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterNewEpisodes.
  ///
  /// In en, this message translates to:
  /// **'New episode'**
  String get filterNewEpisodes;

  /// No description provided for @filterReleasing.
  ///
  /// In en, this message translates to:
  /// **'Releasing'**
  String get filterReleasing;

  /// No description provided for @filterFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get filterFinished;

  /// No description provided for @filterNotYetReleased.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get filterNotYetReleased;

  /// No description provided for @filterHiatus.
  ///
  /// In en, this message translates to:
  /// **'On hiatus'**
  String get filterHiatus;

  /// No description provided for @viewModeDetailed.
  ///
  /// In en, this message translates to:
  /// **'Detailed'**
  String get viewModeDetailed;

  /// No description provided for @viewModeCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get viewModeCompact;

  /// No description provided for @viewModeGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get viewModeGrid;

  /// No description provided for @scoreStyleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get scoreStyleMinimal;

  /// No description provided for @scoreStyleCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get scoreStyleCompact;

  /// No description provided for @scoreStyleRank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get scoreStyleRank;

  /// No description provided for @notifCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notifCategoryAll;

  /// No description provided for @notifCategoryActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get notifCategoryActivity;

  /// No description provided for @notifCategoryAiring.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get notifCategoryAiring;

  /// No description provided for @notifCategoryFollows.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get notifCategoryFollows;

  /// No description provided for @notifCategoryMedia.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get notifCategoryMedia;

  /// No description provided for @duoFilterBothWatching.
  ///
  /// In en, this message translates to:
  /// **'Watching together'**
  String get duoFilterBothWatching;

  /// No description provided for @duoFilterBothCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed together'**
  String get duoFilterBothCompleted;

  /// No description provided for @duoSortAgreement.
  ///
  /// In en, this message translates to:
  /// **'Most agreement'**
  String get duoSortAgreement;

  /// No description provided for @duoSortDisagreement.
  ///
  /// In en, this message translates to:
  /// **'Most disagreement'**
  String get duoSortDisagreement;

  /// No description provided for @duoSortFriendScore.
  ///
  /// In en, this message translates to:
  /// **'Friend\'s score'**
  String get duoSortFriendScore;

  /// No description provided for @duoFilterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get duoFilterCompleted;

  /// No description provided for @duoFilterHighScore.
  ///
  /// In en, this message translates to:
  /// **'Score ≥ 8'**
  String get duoFilterHighScore;

  /// No description provided for @duoFilterCurrent.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get duoFilterCurrent;

  /// No description provided for @duoSortTopScore.
  ///
  /// In en, this message translates to:
  /// **'Top score'**
  String get duoSortTopScore;

  /// No description provided for @duoConfidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence ({count} scores in common)'**
  String duoConfidenceHigh(int count);

  /// No description provided for @duoConfidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence ({count} scores in common)'**
  String duoConfidenceMedium(int count);

  /// No description provided for @duoConfidenceLowOne.
  ///
  /// In en, this message translates to:
  /// **'Early estimate (1 score in common)'**
  String get duoConfidenceLowOne;

  /// No description provided for @duoConfidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Early estimate ({count} scores in common)'**
  String duoConfidenceLow(int count);

  /// No description provided for @activityWatchedEp.
  ///
  /// In en, this message translates to:
  /// **'Watched ep. {range} of '**
  String activityWatchedEp(String range);

  /// No description provided for @activityWatchedEps.
  ///
  /// In en, this message translates to:
  /// **'Watched eps. {range} of '**
  String activityWatchedEps(String range);

  /// No description provided for @activityWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched '**
  String get activityWatched;

  /// No description provided for @activityReadCh.
  ///
  /// In en, this message translates to:
  /// **'Read ch. {range} of '**
  String activityReadCh(String range);

  /// No description provided for @activityReadChs.
  ///
  /// In en, this message translates to:
  /// **'Read chs. {range} of '**
  String activityReadChs(String range);

  /// No description provided for @activityRead.
  ///
  /// In en, this message translates to:
  /// **'Read '**
  String get activityRead;

  /// No description provided for @activityCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed '**
  String get activityCompleted;

  /// No description provided for @activityPlansToRead.
  ///
  /// In en, this message translates to:
  /// **'Plans to read '**
  String get activityPlansToRead;

  /// No description provided for @activityPlansToWatch.
  ///
  /// In en, this message translates to:
  /// **'Plans to watch '**
  String get activityPlansToWatch;

  /// No description provided for @activityDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped '**
  String get activityDropped;

  /// No description provided for @activityPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused '**
  String get activityPaused;

  /// No description provided for @youAndFriend.
  ///
  /// In en, this message translates to:
  /// **'You and {name}'**
  String youAndFriend(String name);

  /// No description provided for @notStartedYet.
  ///
  /// In en, this message translates to:
  /// **'About to start'**
  String get notStartedYet;

  /// No description provided for @youAndCount.
  ///
  /// In en, this message translates to:
  /// **'You and {count} others'**
  String youAndCount(int count);

  /// No description provided for @friendsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 friend} other{{count} friends}}'**
  String friendsCount(int count);

  /// No description provided for @feedFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedFilterAll;

  /// No description provided for @feedFilterLists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get feedFilterLists;

  /// No description provided for @feedFilterPosts.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get feedFilterPosts;

  /// No description provided for @notifEpisodeOf.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode} of '**
  String notifEpisodeOf(int episode);

  /// No description provided for @notifNewEpisodeOf.
  ///
  /// In en, this message translates to:
  /// **'New episode of '**
  String get notifNewEpisodeOf;

  /// No description provided for @notifAired.
  ///
  /// In en, this message translates to:
  /// **' has aired.'**
  String get notifAired;

  /// No description provided for @notifFollowing.
  ///
  /// In en, this message translates to:
  /// **' started following you.'**
  String get notifFollowing;

  /// No description provided for @notifFollowRequest.
  ///
  /// In en, this message translates to:
  /// **' sent you a follow request.'**
  String get notifFollowRequest;

  /// No description provided for @notifFollowAccepted.
  ///
  /// In en, this message translates to:
  /// **' accepted your follow request.'**
  String get notifFollowAccepted;

  /// No description provided for @notifActivityReply.
  ///
  /// In en, this message translates to:
  /// **' replied to your activity.'**
  String get notifActivityReply;

  /// No description provided for @notifActivityReplySubscribed.
  ///
  /// In en, this message translates to:
  /// **' replied to an activity you follow.'**
  String get notifActivityReplySubscribed;

  /// No description provided for @notifActivityLike.
  ///
  /// In en, this message translates to:
  /// **' liked your activity.'**
  String get notifActivityLike;

  /// No description provided for @notifActivityReplyLike.
  ///
  /// In en, this message translates to:
  /// **' liked your comment.'**
  String get notifActivityReplyLike;

  /// No description provided for @notifActivityMention.
  ///
  /// In en, this message translates to:
  /// **' mentioned you in an activity.'**
  String get notifActivityMention;

  /// No description provided for @notifActivityMessage.
  ///
  /// In en, this message translates to:
  /// **' sent a message to your profile.'**
  String get notifActivityMessage;

  /// No description provided for @notifThreadMention.
  ///
  /// In en, this message translates to:
  /// **' mentioned you in the forum.'**
  String get notifThreadMention;

  /// No description provided for @notifThreadReply.
  ///
  /// In en, this message translates to:
  /// **' replied to you in the forum.'**
  String get notifThreadReply;

  /// No description provided for @notifThreadSubscribed.
  ///
  /// In en, this message translates to:
  /// **' commented on a thread you follow.'**
  String get notifThreadSubscribed;

  /// No description provided for @notifThreadCommentLike.
  ///
  /// In en, this message translates to:
  /// **' liked your forum comment.'**
  String get notifThreadCommentLike;

  /// No description provided for @notifThreadLike.
  ///
  /// In en, this message translates to:
  /// **' liked your forum thread.'**
  String get notifThreadLike;

  /// No description provided for @notifRelatedAdded.
  ///
  /// In en, this message translates to:
  /// **' was added as a related title.'**
  String get notifRelatedAdded;

  /// No description provided for @notifDataChanged.
  ///
  /// In en, this message translates to:
  /// **' had its data updated on AniList.'**
  String get notifDataChanged;

  /// No description provided for @notifMerged.
  ///
  /// In en, this message translates to:
  /// **' was merged in the catalog.'**
  String get notifMerged;

  /// No description provided for @notifDeleted.
  ///
  /// In en, this message translates to:
  /// **' was removed from the AniList catalog.'**
  String get notifDeleted;

  /// No description provided for @notifGeneric.
  ///
  /// In en, this message translates to:
  /// **' sent a notification.'**
  String get notifGeneric;

  /// No description provided for @sortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get sortTrending;

  /// No description provided for @sortPopularity.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get sortPopularity;

  /// No description provided for @sortTopScore.
  ///
  /// In en, this message translates to:
  /// **'Top Score'**
  String get sortTopScore;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @oneActiveDayHint.
  ///
  /// In en, this message translates to:
  /// **'1 active day • tap a day'**
  String get oneActiveDayHint;

  /// No description provided for @activeDaysHint.
  ///
  /// In en, this message translates to:
  /// **'{count} active days • tap a day'**
  String activeDaysHint(int count);

  /// No description provided for @oneTitleIn.
  ///
  /// In en, this message translates to:
  /// **'1 title in '**
  String get oneTitleIn;

  /// No description provided for @titlesIn.
  ///
  /// In en, this message translates to:
  /// **'{count} titles in '**
  String titlesIn(int count);

  /// No description provided for @episodesShortValue.
  ///
  /// In en, this message translates to:
  /// **'{value} eps'**
  String episodesShortValue(String value);

  /// No description provided for @chaptersShortValue.
  ///
  /// In en, this message translates to:
  /// **'{value} ch.'**
  String chaptersShortValue(String value);

  /// No description provided for @malStepQueryingMal.
  ///
  /// In en, this message translates to:
  /// **'Querying MyAnimeList...'**
  String get malStepQueryingMal;

  /// No description provided for @malStepFetchingAnimeList.
  ///
  /// In en, this message translates to:
  /// **'Fetching {username}\'s anime list...'**
  String malStepFetchingAnimeList(String username);

  /// No description provided for @malStepFetchingMangaList.
  ///
  /// In en, this message translates to:
  /// **'Fetching {username}\'s manga list...'**
  String malStepFetchingMangaList(String username);

  /// No description provided for @malStepFetchingAnimeCount.
  ///
  /// In en, this message translates to:
  /// **'Fetching anime ({count} loaded)...'**
  String malStepFetchingAnimeCount(int count);

  /// No description provided for @malStepFetchingMangaCount.
  ///
  /// In en, this message translates to:
  /// **'Fetching manga ({count} loaded)...'**
  String malStepFetchingMangaCount(int count);

  /// No description provided for @malStepFetchingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Fetching {username}\'s favorites...'**
  String malStepFetchingFavorites(String username);

  /// No description provided for @malStepMatchingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Matching favorites on AniList...'**
  String get malStepMatchingFavorites;

  /// No description provided for @malStepStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting import...'**
  String get malStepStarting;

  /// No description provided for @malStepCheckingAnime.
  ///
  /// In en, this message translates to:
  /// **'Checking your current anime list...'**
  String get malStepCheckingAnime;

  /// No description provided for @malStepCheckingManga.
  ///
  /// In en, this message translates to:
  /// **'Checking your current manga list...'**
  String get malStepCheckingManga;

  /// No description provided for @malStepWaitingRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Waiting for AniList rate limit ({seconds}s)...'**
  String malStepWaitingRateLimit(int seconds);

  /// No description provided for @malStepMappingAnime.
  ///
  /// In en, this message translates to:
  /// **'Mapping {count} anime IDs...'**
  String malStepMappingAnime(int count);

  /// No description provided for @malStepMappingManga.
  ///
  /// In en, this message translates to:
  /// **'Mapping {count} manga IDs...'**
  String malStepMappingManga(int count);

  /// No description provided for @malStepImportingAnime.
  ///
  /// In en, this message translates to:
  /// **'Importing anime...'**
  String get malStepImportingAnime;

  /// No description provided for @malStepImportingManga.
  ///
  /// In en, this message translates to:
  /// **'Importing manga...'**
  String get malStepImportingManga;

  /// No description provided for @malStepImportingAnimeCount.
  ///
  /// In en, this message translates to:
  /// **'Importing anime ({count}/{total})...'**
  String malStepImportingAnimeCount(int count, int total);

  /// No description provided for @malStepImportingMangaCount.
  ///
  /// In en, this message translates to:
  /// **'Importing manga ({count}/{total})...'**
  String malStepImportingMangaCount(int count, int total);

  /// No description provided for @malStepImportingFavoritesCount.
  ///
  /// In en, this message translates to:
  /// **'Importing favorites ({count}/{total})...'**
  String malStepImportingFavoritesCount(int count, int total);

  /// No description provided for @zeroToMax.
  ///
  /// In en, this message translates to:
  /// **'0 to {max}'**
  String zeroToMax(int max);

  /// No description provided for @followerSingular.
  ///
  /// In en, this message translates to:
  /// **'follower'**
  String get followerSingular;

  /// No description provided for @followersPlural.
  ///
  /// In en, this message translates to:
  /// **'followers'**
  String get followersPlural;

  /// No description provided for @followingLower.
  ///
  /// In en, this message translates to:
  /// **'following'**
  String get followingLower;

  /// No description provided for @detailsSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'DETAILS'**
  String get detailsSectionHeader;

  /// No description provided for @socialSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'SOCIAL'**
  String get socialSectionHeader;

  /// No description provided for @signingInTitle.
  ///
  /// In en, this message translates to:
  /// **'Linking your account'**
  String get signingInTitle;

  /// No description provided for @signingInMessage.
  ///
  /// In en, this message translates to:
  /// **'Getting your profile and lists from AniList.'**
  String get signingInMessage;

  /// No description provided for @goToExplore.
  ///
  /// In en, this message translates to:
  /// **'Go to Explore'**
  String get goToExplore;

  /// No description provided for @nextEpisodeIn.
  ///
  /// In en, this message translates to:
  /// **'Ep {episode} in {countdown}'**
  String nextEpisodeIn(int episode, String countdown);

  /// No description provided for @nextEpisodeInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Ep {episode} in 1 day} other{Ep {episode} in {days} days}}'**
  String nextEpisodeInDays(int days, int episode);

  /// No description provided for @episodesToWatch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode to watch} other{{count} episodes to watch}}'**
  String episodesToWatch(int count);

  /// No description provided for @chaptersToRead.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter to read} other{{count} chapters to read}}'**
  String chaptersToRead(int count);

  /// No description provided for @episodeReached.
  ///
  /// In en, this message translates to:
  /// **'Ep. {number}'**
  String episodeReached(int number);

  /// No description provided for @chapterReached.
  ///
  /// In en, this message translates to:
  /// **'Ch. {number}'**
  String chapterReached(int number);

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Português (Brasil)'**
  String get languagePortuguese;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @removeRecentSearch.
  ///
  /// In en, this message translates to:
  /// **'Remove from history'**
  String get removeRecentSearch;

  /// No description provided for @seeAllResultsFor.
  ///
  /// In en, this message translates to:
  /// **'See all results for \"{query}\"'**
  String seeAllResultsFor(String query);

  /// No description provided for @noSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'No suggestions yet: AniList matches whole words, so finish the word or see all results.'**
  String get noSuggestionsHint;

  /// No description provided for @suggestionsPausedHint.
  ///
  /// In en, this message translates to:
  /// **'Suggestions are paused for a moment, to spare AniList\'s request limit. See all results to search now.'**
  String get suggestionsPausedHint;

  /// No description provided for @addedToList.
  ///
  /// In en, this message translates to:
  /// **'{title} added to {status}.'**
  String addedToList(String title, String status);

  /// No description provided for @episodeAlertsChannel.
  ///
  /// In en, this message translates to:
  /// **'New episodes'**
  String get episodeAlertsChannel;

  /// No description provided for @episodeAlertsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'When an episode of an anime you\'re watching airs.'**
  String get episodeAlertsChannelDescription;

  /// No description provided for @episodeAlertBody.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode} is out'**
  String episodeAlertBody(int episode);

  /// No description provided for @activityAlertsChannel.
  ///
  /// In en, this message translates to:
  /// **'AniList activity'**
  String get activityAlertsChannel;

  /// No description provided for @activityAlertsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Replies, likes, mentions, follows and new releases from your AniList account.'**
  String get activityAlertsChannelDescription;

  /// No description provided for @phoneNotificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for AniX on this phone, so none of these reach it.'**
  String get phoneNotificationsBlocked;

  /// No description provided for @phoneNotificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get phoneNotificationsAllow;

  /// No description provided for @phoneNotificationsBattery.
  ///
  /// In en, this message translates to:
  /// **'Android may hold or drop these alerts to save battery. Let AniX run in the background so they always arrive.'**
  String get phoneNotificationsBattery;

  /// No description provided for @updateAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// No description provided for @updateVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String updateVersion(String version);

  /// No description provided for @updateVersionWithSize.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {sizeMb} MB'**
  String updateVersionWithSize(String version, String sizeMb);

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent}%'**
  String updateDownloading(int percent);

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateErrorDownload.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t download the update. Try again in a moment.'**
  String get updateErrorDownload;

  /// No description provided for @updateErrorCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The download came out damaged. Try again.'**
  String get updateErrorCorrupt;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @textCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied'**
  String get textCopied;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @anySeason.
  ///
  /// In en, this message translates to:
  /// **'Any season'**
  String get anySeason;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get endDate;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get sortOrder;

  /// No description provided for @sortLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get sortLatest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @sortBestFirst.
  ///
  /// In en, this message translates to:
  /// **'Best first'**
  String get sortBestFirst;

  /// No description provided for @sortBestLast.
  ///
  /// In en, this message translates to:
  /// **'Best last'**
  String get sortBestLast;

  /// No description provided for @sortHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get sortHighest;

  /// No description provided for @sortLowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get sortLowest;

  /// No description provided for @sortMost.
  ///
  /// In en, this message translates to:
  /// **'Most'**
  String get sortMost;

  /// No description provided for @sortFewest.
  ///
  /// In en, this message translates to:
  /// **'Fewest'**
  String get sortFewest;

  /// No description provided for @sortAToZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get sortAToZ;

  /// No description provided for @sortZToA.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get sortZToA;

  /// No description provided for @sortNextEpisode.
  ///
  /// In en, this message translates to:
  /// **'Next episode'**
  String get sortNextEpisode;

  /// No description provided for @sortLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get sortLength;

  /// No description provided for @sortAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get sortAdded;

  /// No description provided for @sortReleaseDate.
  ///
  /// In en, this message translates to:
  /// **'Release date'**
  String get sortReleaseDate;

  /// No description provided for @sortByPopularity.
  ///
  /// In en, this message translates to:
  /// **'Popularity'**
  String get sortByPopularity;

  /// No description provided for @sortFinishDate.
  ///
  /// In en, this message translates to:
  /// **'Finish date'**
  String get sortFinishDate;

  /// No description provided for @sortAniListScoreShort.
  ///
  /// In en, this message translates to:
  /// **'AniList score'**
  String get sortAniListScoreShort;

  /// No description provided for @sortSooner.
  ///
  /// In en, this message translates to:
  /// **'Sooner'**
  String get sortSooner;

  /// No description provided for @sortLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get sortLater;

  /// No description provided for @sortShortest.
  ///
  /// In en, this message translates to:
  /// **'Shortest'**
  String get sortShortest;

  /// No description provided for @sortLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest'**
  String get sortLongest;

  /// No description provided for @sortLeast.
  ///
  /// In en, this message translates to:
  /// **'Least'**
  String get sortLeast;

  /// No description provided for @pickInclude.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get pickInclude;

  /// No description provided for @pickExclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get pickExclude;

  /// No description provided for @pickedOut.
  ///
  /// In en, this message translates to:
  /// **'No {name}'**
  String pickedOut(String name);

  /// No description provided for @pickModeHint.
  ///
  /// In en, this message translates to:
  /// **'What a tap does'**
  String get pickModeHint;

  /// No description provided for @listEndMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the end'**
  String get listEndMessage;

  /// No description provided for @milestoneAnimeCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} anime completed!'**
  String milestoneAnimeCompleted(int count);

  /// No description provided for @milestoneMangaCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count} manga completed!'**
  String milestoneMangaCompleted(int count);

  /// No description provided for @milestoneEpisodesWatched.
  ///
  /// In en, this message translates to:
  /// **'{count} episodes watched!'**
  String milestoneEpisodesWatched(int count);

  /// No description provided for @milestoneChaptersRead.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters read!'**
  String milestoneChaptersRead(int count);

  /// Title of the sheet (and avatar tooltip) about changing the avatar and banner on AniList's site.
  ///
  /// In en, this message translates to:
  /// **'Avatar and banner'**
  String get editProfileImagesTitle;

  /// No description provided for @editProfileImagesBody.
  ///
  /// In en, this message translates to:
  /// **'AniList only lets you change these images on its website. Save them there, then come back: your profile refreshes on its own.'**
  String get editProfileImagesBody;

  /// No description provided for @editProfileImagesAction.
  ///
  /// In en, this message translates to:
  /// **'Open AniList settings'**
  String get editProfileImagesAction;

  /// Section or detail in a profile Activity tab.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get activityThisWeek;

  /// Section or detail in a profile Activity tab.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get activityLastWeek;

  /// Section or detail in a profile Activity tab.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get activityEarlier;

  /// How many updates one activity row groups.
  ///
  /// In en, this message translates to:
  /// **'{count} updates'**
  String activityUpdatesCount(int count);

  /// Under a shared title in Compare: both gave it the same score.
  ///
  /// In en, this message translates to:
  /// **'Same score'**
  String get duoSameScore;

  /// Under a shared title in Compare: the two scores differ a lot (gap out of 10).
  ///
  /// In en, this message translates to:
  /// **'Apart by {gap}'**
  String duoScoresApart(String gap);

  /// Under a shared title in Compare: the two scores differ a little (gap out of 10).
  ///
  /// In en, this message translates to:
  /// **'{gap} apart'**
  String duoScoreGap(String gap);

  /// Above the affinity percentage in Compare.
  ///
  /// In en, this message translates to:
  /// **'You and {name}'**
  String duoYouAnd(String name);

  /// Below the big affinity percentage in Compare, e.g. "78%" / "affinity".
  ///
  /// In en, this message translates to:
  /// **'affinity'**
  String get duoAffinityLabel;

  /// Button under the affinity in Compare that opens the breakdown.
  ///
  /// In en, this message translates to:
  /// **'How it’s calculated'**
  String get duoHowCalculated;

  /// After the title count in Compare > Exclusive: a long press adds a title to your Planning list.
  ///
  /// In en, this message translates to:
  /// **'hold one to save it'**
  String get duoHoldToSave;

  /// No description provided for @notifEpisodeRange.
  ///
  /// In en, this message translates to:
  /// **'Episodes {first} to {last}'**
  String notifEpisodeRange(int first, int last);

  /// No description provided for @notifEpisodeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} episodes'**
  String notifEpisodeCount(int count);

  /// Between "Episodes 3 to 10" and the title.
  ///
  /// In en, this message translates to:
  /// **' of '**
  String get notifEpisodesOfJoin;

  /// After the title, for several episodes.
  ///
  /// In en, this message translates to:
  /// **' aired.'**
  String get notifAiredMany;

  /// No description provided for @notifCount.
  ///
  /// In en, this message translates to:
  /// **'{count} notifications'**
  String notifCount(int count);

  /// No description provided for @notifUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get notifUnread;

  /// No description provided for @notifEpisodeNumber.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode}'**
  String notifEpisodeNumber(int episode);

  /// No description provided for @calendarEpisodeIn.
  ///
  /// In en, this message translates to:
  /// **'Ep. {episode} · in {time}'**
  String calendarEpisodeIn(int episode, String time);

  /// No description provided for @calendarEpisodeAired.
  ///
  /// In en, this message translates to:
  /// **'Ep. {episode} · out now'**
  String calendarEpisodeAired(int episode);

  /// No description provided for @calendarOnMyList.
  ///
  /// In en, this message translates to:
  /// **'On my list'**
  String get calendarOnMyList;

  /// No description provided for @statsMostWatched.
  ///
  /// In en, this message translates to:
  /// **'What you watch most'**
  String get statsMostWatched;

  /// No description provided for @statsMostRead.
  ///
  /// In en, this message translates to:
  /// **'What you read most'**
  String get statsMostRead;

  /// Stats block title on someone else's profile: their top genres, sources, formats and studios.
  ///
  /// In en, this message translates to:
  /// **'Most common'**
  String get statsMostSeenOther;

  /// No description provided for @statsYouVsMost.
  ///
  /// In en, this message translates to:
  /// **'You vs. most people'**
  String get statsYouVsMost;

  /// No description provided for @statsNameVsMost.
  ///
  /// In en, this message translates to:
  /// **'{name} vs. most people'**
  String statsNameVsMost(String name);

  /// No description provided for @statsLikedMore.
  ///
  /// In en, this message translates to:
  /// **'Liked more'**
  String get statsLikedMore;

  /// No description provided for @statsLikedLess.
  ///
  /// In en, this message translates to:
  /// **'Liked less'**
  String get statsLikedLess;

  /// No description provided for @statsStudios.
  ///
  /// In en, this message translates to:
  /// **'Studios'**
  String get statsStudios;

  /// No description provided for @statsSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get statsSource;

  /// No description provided for @statsLegendWatched.
  ///
  /// In en, this message translates to:
  /// **'How much you watch'**
  String get statsLegendWatched;

  /// No description provided for @statsLegendRead.
  ///
  /// In en, this message translates to:
  /// **'How much you read'**
  String get statsLegendRead;

  /// No description provided for @statsLegendLiked.
  ///
  /// In en, this message translates to:
  /// **'How much you like it'**
  String get statsLegendLiked;

  /// No description provided for @statsShareOfTotal.
  ///
  /// In en, this message translates to:
  /// **'Share of the total'**
  String get statsShareOfTotal;

  /// No description provided for @statsBubbleSize.
  ///
  /// In en, this message translates to:
  /// **'Size: titles'**
  String get statsBubbleSize;

  /// No description provided for @statsHighestMean.
  ///
  /// In en, this message translates to:
  /// **'Highest mean score'**
  String get statsHighestMean;

  /// No description provided for @statsLowestMean.
  ///
  /// In en, this message translates to:
  /// **'Lowest mean score'**
  String get statsLowestMean;

  /// No description provided for @statsRankByTitles.
  ///
  /// In en, this message translates to:
  /// **'No. {rank} by titles'**
  String statsRankByTitles(int rank);

  /// No description provided for @duoTasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your tastes'**
  String get duoTasteTitle;

  /// No description provided for @duoTasteCaption.
  ///
  /// In en, this message translates to:
  /// **'% of each one\'s list'**
  String get duoTasteCaption;

  /// No description provided for @duoTasteSimilar.
  ///
  /// In en, this message translates to:
  /// **'Similar here'**
  String get duoTasteSimilar;

  /// No description provided for @duoTasteMoreYours.
  ///
  /// In en, this message translates to:
  /// **'More present in your list'**
  String get duoTasteMoreYours;

  /// No description provided for @duoTasteMoreTheirs.
  ///
  /// In en, this message translates to:
  /// **'More present in {name}\'s list'**
  String duoTasteMoreTheirs(String name);

  /// No description provided for @duoSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side by side'**
  String get duoSideBySide;

  /// No description provided for @duoHoursWatched.
  ///
  /// In en, this message translates to:
  /// **'Hours watched'**
  String get duoHoursWatched;

  /// No description provided for @duoEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get duoEpisodes;

  /// No description provided for @duoVolumes.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get duoVolumes;

  /// No description provided for @duoTitles.
  ///
  /// In en, this message translates to:
  /// **'Titles'**
  String get duoTitles;

  /// No description provided for @duoScoresTitle.
  ///
  /// In en, this message translates to:
  /// **'How you score'**
  String get duoScoresTitle;

  /// No description provided for @duoScoresCaption.
  ///
  /// In en, this message translates to:
  /// **'% of each one\'s scores'**
  String get duoScoresCaption;

  /// No description provided for @duoScoreName.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String duoScoreName(int score);

  /// No description provided for @duoYouStricter.
  ///
  /// In en, this message translates to:
  /// **'You\'re the stricter one: your mean is {mine}, {name}\'s is {theirs}'**
  String duoYouStricter(String mine, String name, String theirs);

  /// No description provided for @duoNameStricter.
  ///
  /// In en, this message translates to:
  /// **'{name} is the stricter one: mean {theirs}, yours is {mine}'**
  String duoNameStricter(String name, String theirs, String mine);

  /// No description provided for @duoSimilarStrictness.
  ///
  /// In en, this message translates to:
  /// **'About equally strict: your mean is {mine}, {name}\'s is {theirs}'**
  String duoSimilarStrictness(String mine, String name, String theirs);

  /// No description provided for @duoDisagreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Where you disagree'**
  String get duoDisagreeTitle;

  /// No description provided for @duoYouLikedMore.
  ///
  /// In en, this message translates to:
  /// **'You liked it more'**
  String get duoYouLikedMore;

  /// No description provided for @duoNameLikedMore.
  ///
  /// In en, this message translates to:
  /// **'{name} liked it more'**
  String duoNameLikedMore(String name);

  /// No description provided for @statsShareOfList.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the list'**
  String statsShareOfList(int percent);

  /// No description provided for @statsShareOfScores.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the scores'**
  String statsShareOfScores(int percent);

  /// No description provided for @statsPeakYear.
  ///
  /// In en, this message translates to:
  /// **'The year with the most titles'**
  String get statsPeakYear;

  /// No description provided for @statsHoursLower.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get statsHoursLower;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @statsHours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get statsHours;

  /// No description provided for @timeAgoDaysRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}d ago'**
  String timeAgoDaysRange(int from, int to);

  /// No description provided for @timeAgoHoursRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to}h ago'**
  String timeAgoHoursRange(int from, int to);

  /// No description provided for @feedDeckAnimeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} anime'**
  String feedDeckAnimeCount(int count);

  /// No description provided for @feedDeckMangaCount.
  ///
  /// In en, this message translates to:
  /// **'{count} manga'**
  String feedDeckMangaCount(int count);

  /// No description provided for @feedDeckTitleCount.
  ///
  /// In en, this message translates to:
  /// **'{count} titles'**
  String feedDeckTitleCount(int count);

  /// No description provided for @feedDeckTitles.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {count} more'**
  String feedDeckTitles(String first, String second, int count);

  /// No description provided for @feedTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get feedTabAll;

  /// No description provided for @feedTabFriends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get feedTabFriends;

  /// No description provided for @feedDeckWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched episodes of '**
  String get feedDeckWatched;

  /// No description provided for @feedDeckRead.
  ///
  /// In en, this message translates to:
  /// **'Read chapters of '**
  String get feedDeckRead;

  /// No description provided for @giveScore.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get giveScore;

  /// No description provided for @countToWatch.
  ///
  /// In en, this message translates to:
  /// **'{count} to watch'**
  String countToWatch(int count);

  /// No description provided for @rewatchedTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{rewatched once} other{rewatched {count} times}}'**
  String rewatchedTimes(int count);

  /// No description provided for @rereadTimes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{reread once} other{reread {count} times}}'**
  String rereadTimes(int count);

  /// No description provided for @markNextEpisode.
  ///
  /// In en, this message translates to:
  /// **'Mark the next episode as watched'**
  String get markNextEpisode;

  /// No description provided for @markNextChapter.
  ///
  /// In en, this message translates to:
  /// **'Mark the next chapter as read'**
  String get markNextChapter;

  /// No description provided for @viewModeSection.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get viewModeSection;

  /// No description provided for @pickTapHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to include, again to hide'**
  String get pickTapHint;

  /// No description provided for @searchTagsHint.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get searchTagsHint;

  /// No description provided for @loadingTags.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingTags;

  /// No description provided for @searchGenresHint.
  ///
  /// In en, this message translates to:
  /// **'Search genres'**
  String get searchGenresHint;

  /// No description provided for @withoutGenre.
  ///
  /// In en, this message translates to:
  /// **'without {genre}'**
  String withoutGenre(String genre);

  /// No description provided for @yearSingle.
  ///
  /// In en, this message translates to:
  /// **'One year'**
  String get yearSingle;

  /// No description provided for @yearSince.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get yearSince;

  /// No description provided for @yearBetween.
  ///
  /// In en, this message translates to:
  /// **'Between'**
  String get yearBetween;

  /// No description provided for @postingRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you post'**
  String get postingRulesTitle;

  /// No description provided for @postingRulesMessage.
  ///
  /// In en, this message translates to:
  /// **'What you write goes to AniList and anyone can see it. No harassment, hate, threats, sexual content, spam or anything illegal.'**
  String get postingRulesMessage;

  /// No description provided for @acceptTerms.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms and continue'**
  String get acceptTerms;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get termsOfUse;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @contactDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactDeveloper;

  /// No description provided for @malExportHint.
  ///
  /// In en, this message translates to:
  /// **'Export your list on MyAnimeList (Settings > Export) and pick the file here.'**
  String get malExportHint;

  /// No description provided for @duoShare.
  ///
  /// In en, this message translates to:
  /// **'Share comparison'**
  String get duoShare;

  /// No description provided for @duoCardStyleSuri.
  ///
  /// In en, this message translates to:
  /// **'With Suri'**
  String get duoCardStyleSuri;

  /// No description provided for @duoCardStyleFaces.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get duoCardStyleFaces;

  /// No description provided for @duoCardStyleCover.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get duoCardStyleCover;

  /// No description provided for @duoCardStyleScoreboard.
  ///
  /// In en, this message translates to:
  /// **'Scoreboard'**
  String get duoCardStyleScoreboard;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get shareImage;

  /// No description provided for @shareImageFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the image. Try again.'**
  String get shareImageFailed;

  /// No description provided for @duoCardImageLabel.
  ///
  /// In en, this message translates to:
  /// **'{me} and {friend}: {percent}% affinity'**
  String duoCardImageLabel(String me, String friend, int percent);

  /// No description provided for @duoCardNames.
  ///
  /// In en, this message translates to:
  /// **'{me} and {friend}'**
  String duoCardNames(String me, String friend);

  /// No description provided for @duoCardInCommon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title in common} other{{count} titles in common}}'**
  String duoCardInCommon(int count);

  /// No description provided for @duoCardAffinity.
  ///
  /// In en, this message translates to:
  /// **'Affinity'**
  String get duoCardAffinity;

  /// No description provided for @duoTierSoulmates.
  ///
  /// In en, this message translates to:
  /// **'Soulmates'**
  String get duoTierSoulmates;

  /// No description provided for @duoTierNearlySame.
  ///
  /// In en, this message translates to:
  /// **'Nearly the same taste'**
  String get duoTierNearlySame;

  /// No description provided for @duoTierGoodMatch.
  ///
  /// In en, this message translates to:
  /// **'A good match'**
  String get duoTierGoodMatch;

  /// No description provided for @duoTierHalfway.
  ///
  /// In en, this message translates to:
  /// **'Half and half'**
  String get duoTierHalfway;

  /// No description provided for @duoTierApartAnime.
  ///
  /// In en, this message translates to:
  /// **'To each their own anime'**
  String get duoTierApartAnime;

  /// No description provided for @duoTierApartManga.
  ///
  /// In en, this message translates to:
  /// **'To each their own manga'**
  String get duoTierApartManga;

  /// No description provided for @duoCardLoved.
  ///
  /// In en, this message translates to:
  /// **'Both love'**
  String get duoCardLoved;

  /// No description provided for @duoCardAgreed.
  ///
  /// In en, this message translates to:
  /// **'At least they agree on this'**
  String get duoCardAgreed;

  /// No description provided for @duoCardShared.
  ///
  /// In en, this message translates to:
  /// **'On both lists'**
  String get duoCardShared;

  /// No description provided for @duoCardSameScore.
  ///
  /// In en, this message translates to:
  /// **'Both gave it {score}'**
  String duoCardSameScore(String score);

  /// No description provided for @duoCardScores.
  ///
  /// In en, this message translates to:
  /// **'Scores: {mine} and {friend}'**
  String duoCardScores(String mine, String friend);

  /// No description provided for @duoCardFight.
  ///
  /// In en, this message translates to:
  /// **'Fighting words'**
  String get duoCardFight;

  /// No description provided for @duoCardGave.
  ///
  /// In en, this message translates to:
  /// **'{me} gave {mine}, {friend} gave {theirs}'**
  String duoCardGave(String me, String mine, String friend, String theirs);

  /// No description provided for @duoCardNoFight.
  ///
  /// In en, this message translates to:
  /// **'No score to fight over'**
  String get duoCardNoFight;

  /// No description provided for @duoCardTagline.
  ///
  /// In en, this message translates to:
  /// **'AniList comparison'**
  String get duoCardTagline;

  /// No description provided for @yearCardOpen.
  ///
  /// In en, this message translates to:
  /// **'Your {year} in pictures'**
  String yearCardOpen(String year);

  /// No description provided for @yearCardOpenHint.
  ///
  /// In en, this message translates to:
  /// **'See and share what you finished'**
  String get yearCardOpenHint;

  /// No description provided for @yearCardStylePoster.
  ///
  /// In en, this message translates to:
  /// **'Poster'**
  String get yearCardStylePoster;

  /// No description provided for @yearCardStylePodium.
  ///
  /// In en, this message translates to:
  /// **'Podium'**
  String get yearCardStylePodium;

  /// No description provided for @yearCardStyleMonths.
  ///
  /// In en, this message translates to:
  /// **'Months'**
  String get yearCardStyleMonths;

  /// No description provided for @yearCardStyleNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get yearCardStyleNumbers;

  /// No description provided for @yearCardMine.
  ///
  /// In en, this message translates to:
  /// **'My {year}'**
  String yearCardMine(String year);

  /// No description provided for @yearCardPodium.
  ///
  /// In en, this message translates to:
  /// **'My {year}\npodium'**
  String yearCardPodium(String year);

  /// No description provided for @yearCardCovers.
  ///
  /// In en, this message translates to:
  /// **'{year} in covers'**
  String yearCardCovers(String year);

  /// No description provided for @yearCardOf.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s {year}'**
  String yearCardOf(String name, String year);

  /// No description provided for @yearCardFinished.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{title finished} other{titles finished}}'**
  String yearCardFinished(int count);

  /// No description provided for @yearCardTitles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{title} other{titles}}'**
  String yearCardTitles(int count);

  /// No description provided for @yearCardOfAnime.
  ///
  /// In en, this message translates to:
  /// **'of anime'**
  String get yearCardOfAnime;

  /// No description provided for @yearCardHoursOfAnime.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{hour of anime} other{hours of anime}}'**
  String yearCardHoursOfAnime(int count);

  /// No description provided for @yearCardChapters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{chapter} other{chapters}}'**
  String yearCardChapters(int count);

  /// No description provided for @yearCardInMonth.
  ///
  /// In en, this message translates to:
  /// **'in {month}'**
  String yearCardInMonth(String month);

  /// No description provided for @yearCardAboutDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{about a whole day} other{about {count} days}}'**
  String yearCardAboutDays(int count);

  /// No description provided for @yearCardAnimeAndManga.
  ///
  /// In en, this message translates to:
  /// **'{anime} anime, {manga} manga'**
  String yearCardAnimeAndManga(int anime, int manga);

  /// No description provided for @yearCardOnlyAnime.
  ///
  /// In en, this message translates to:
  /// **'all of them anime'**
  String get yearCardOnlyAnime;

  /// No description provided for @yearCardOnlyManga.
  ///
  /// In en, this message translates to:
  /// **'all of them manga'**
  String get yearCardOnlyManga;

  /// No description provided for @yearCardFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite of the year'**
  String get yearCardFavorite;

  /// No description provided for @yearCardHighlight.
  ///
  /// In en, this message translates to:
  /// **'One of the year'**
  String get yearCardHighlight;

  /// No description provided for @yearCardScore.
  ///
  /// In en, this message translates to:
  /// **'Score: {score}'**
  String yearCardScore(String score);

  /// No description provided for @yearCardGenre.
  ///
  /// In en, this message translates to:
  /// **'Genre of the year: {genre}'**
  String yearCardGenre(String genre);

  /// No description provided for @yearCardBusiest.
  ///
  /// In en, this message translates to:
  /// **'Busiest month: {month}'**
  String yearCardBusiest(String month);

  /// No description provided for @yearCardMoreChapters.
  ///
  /// In en, this message translates to:
  /// **'{count} chapters read too'**
  String yearCardMoreChapters(String count);

  /// No description provided for @yearCardNext.
  ///
  /// In en, this message translates to:
  /// **'Here\'s to {year}'**
  String yearCardNext(String year);

  /// No description provided for @yearCardImageLabel.
  ///
  /// In en, this message translates to:
  /// **'{name}: {count} titles finished in {year}'**
  String yearCardImageLabel(String name, int count, String year);

  /// No description provided for @yearCardShowSuri.
  ///
  /// In en, this message translates to:
  /// **'Show Suri'**
  String get yearCardShowSuri;

  /// No description provided for @seriesSeasons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 season} other{{count} seasons}}'**
  String seriesSeasons(int count);

  /// No description provided for @seriesEpisodes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode} other{{count} episodes}}'**
  String seriesEpisodes(int count);

  /// No description provided for @seriesSeason.
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seriesSeason(int number);

  /// No description provided for @seriesSeasonPart.
  ///
  /// In en, this message translates to:
  /// **'Season {number}, part {part}'**
  String seriesSeasonPart(int number, int part);

  /// No description provided for @seriesFavorite.
  ///
  /// In en, this message translates to:
  /// **'Your top pick'**
  String get seriesFavorite;

  /// No description provided for @seriesYears.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String seriesYears(int from, int to);

  /// No description provided for @mediaYourScore.
  ///
  /// In en, this message translates to:
  /// **'Your score {score}'**
  String mediaYourScore(String score);

  /// No description provided for @mediaNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not started yet'**
  String get mediaNotStarted;

  /// No description provided for @mediaWatchedAll.
  ///
  /// In en, this message translates to:
  /// **'You\'ve watched it all'**
  String get mediaWatchedAll;

  /// No description provided for @mediaReadAll.
  ///
  /// In en, this message translates to:
  /// **'You\'ve read it all'**
  String get mediaReadAll;

  /// No description provided for @mediaFinishedOn.
  ///
  /// In en, this message translates to:
  /// **'Finished on {date}'**
  String mediaFinishedOn(String date);

  /// No description provided for @premieresInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Premieres today} =1{Premieres tomorrow} other{Premieres in {count} days}}'**
  String premieresInDays(int count);

  /// No description provided for @episodesUnit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{episode} other{episodes}}'**
  String episodesUnit(int count);

  /// No description provided for @mediaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get mediaAdd;

  /// No description provided for @mediaWantToWatch.
  ///
  /// In en, this message translates to:
  /// **'Want to watch'**
  String get mediaWantToWatch;

  /// No description provided for @mediaWantToRead.
  ///
  /// In en, this message translates to:
  /// **'Want to read'**
  String get mediaWantToRead;

  /// No description provided for @mediaRewatch.
  ///
  /// In en, this message translates to:
  /// **'Rewatch'**
  String get mediaRewatch;

  /// No description provided for @mediaReread.
  ///
  /// In en, this message translates to:
  /// **'Reread'**
  String get mediaReread;

  /// No description provided for @mediaStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get mediaStudio;

  /// No description provided for @entryEditAll.
  ///
  /// In en, this message translates to:
  /// **'Edit everything'**
  String get entryEditAll;

  /// No description provided for @entryEditAllHint.
  ///
  /// In en, this message translates to:
  /// **'Dates, notes, privacy and removing it'**
  String get entryEditAllHint;

  /// No description provided for @entryRemoveScore.
  ///
  /// In en, this message translates to:
  /// **'Remove score'**
  String get entryRemoveScore;

  /// No description provided for @seriesNotOnList.
  ///
  /// In en, this message translates to:
  /// **'Not on your list'**
  String get seriesNotOnList;

  /// No description provided for @seriesPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get seriesPlan;

  /// No description provided for @seriesExtras.
  ///
  /// In en, this message translates to:
  /// **'More of this series'**
  String get seriesExtras;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @reviewLikes.
  ///
  /// In en, this message translates to:
  /// **'{likes} of {total} liked it'**
  String reviewLikes(int likes, int total);

  /// No description provided for @reviewSpoiler.
  ///
  /// In en, this message translates to:
  /// **'Spoiler, tap to show'**
  String get reviewSpoiler;

  /// No description provided for @reviewImage.
  ///
  /// In en, this message translates to:
  /// **'Open image'**
  String get reviewImage;

  /// No description provided for @reviewVideo.
  ///
  /// In en, this message translates to:
  /// **'Open video'**
  String get reviewVideo;

  /// No description provided for @reviewSortMostLiked.
  ///
  /// In en, this message translates to:
  /// **'Most liked'**
  String get reviewSortMostLiked;

  /// No description provided for @reviewSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get reviewSortNewest;

  /// No description provided for @reviewQuestion.
  ///
  /// In en, this message translates to:
  /// **'Did you like this review?'**
  String get reviewQuestion;

  /// No description provided for @reviewLike.
  ///
  /// In en, this message translates to:
  /// **'I liked it'**
  String get reviewLike;

  /// No description provided for @reviewDislike.
  ///
  /// In en, this message translates to:
  /// **'I didn\'t like it'**
  String get reviewDislike;

  /// No description provided for @signInToVote.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to vote on reviews.'**
  String get signInToVote;

  /// No description provided for @reviewsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the reviews'**
  String get reviewsLoadError;

  /// No description provided for @reviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the review'**
  String get reviewLoadError;

  /// No description provided for @reviewsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get reviewsEmptyTitle;

  /// No description provided for @reviewsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody has reviewed this title on AniList.'**
  String get reviewsEmptyMessage;

  /// No description provided for @discussions.
  ///
  /// In en, this message translates to:
  /// **'Discussions'**
  String get discussions;

  /// No description provided for @discussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get discussion;

  /// No description provided for @threadSortRecent.
  ///
  /// In en, this message translates to:
  /// **'Latest replies'**
  String get threadSortRecent;

  /// No description provided for @threadSortMostReplied.
  ///
  /// In en, this message translates to:
  /// **'Most discussed'**
  String get threadSortMostReplied;

  /// No description provided for @threadLastReply.
  ///
  /// In en, this message translates to:
  /// **'Last comment {when}'**
  String threadLastReply(String when);

  /// No description provided for @threadsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the discussions'**
  String get threadsLoadError;

  /// No description provided for @threadsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No discussions yet'**
  String get threadsEmptyTitle;

  /// No description provided for @threadsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody has started a discussion about this title on AniList.'**
  String get threadsEmptyMessage;

  /// No description provided for @errorThreadNotFound.
  ///
  /// In en, this message translates to:
  /// **'Discussion not found.'**
  String get errorThreadNotFound;

  /// No description provided for @errorActivityNotFound.
  ///
  /// In en, this message translates to:
  /// **'Activity not found. It may have been deleted.'**
  String get errorActivityNotFound;

  /// No description provided for @activityLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the activity'**
  String get activityLoadError;

  /// No description provided for @threadLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the discussion'**
  String get threadLoadError;

  /// No description provided for @seeAllComments.
  ///
  /// In en, this message translates to:
  /// **'See all comments'**
  String get seeAllComments;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @openInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open in browser'**
  String get openInBrowser;

  /// No description provided for @signInToLike.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to like posts.'**
  String get signInToLike;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @mediaGenresAndTags.
  ///
  /// In en, this message translates to:
  /// **'Genres and tags'**
  String get mediaGenresAndTags;

  /// No description provided for @mediaTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get mediaTags;

  /// No description provided for @mediaTagSpoilersTitle.
  ///
  /// In en, this message translates to:
  /// **'Spoilers'**
  String get mediaTagSpoilersTitle;

  /// No description provided for @mediaTagSpoilers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 spoiler} other{Show {count} spoilers}}'**
  String mediaTagSpoilers(int count);

  /// No description provided for @mediaRankings.
  ///
  /// In en, this message translates to:
  /// **'Ranking'**
  String get mediaRankings;

  /// No description provided for @mediaRankingAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get mediaRankingAllTime;

  /// No description provided for @mediaHighestRated.
  ///
  /// In en, this message translates to:
  /// **'Highest rated'**
  String get mediaHighestRated;

  /// No description provided for @mediaMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get mediaMostPopular;

  /// No description provided for @mediaOnLists.
  ///
  /// In en, this message translates to:
  /// **'On people\'s lists'**
  String get mediaOnLists;

  /// No description provided for @mediaPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{person} other{people}}'**
  String mediaPeople(int count);

  /// No description provided for @mediaPeopleHeader.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get mediaPeopleHeader;

  /// No description provided for @mediaShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get mediaShare;

  /// No description provided for @mediaShareOfScores.
  ///
  /// In en, this message translates to:
  /// **'{percent} of the scores'**
  String mediaShareOfScores(String percent);

  /// No description provided for @mediaShareOfLists.
  ///
  /// In en, this message translates to:
  /// **'{percent} of the lists'**
  String mediaShareOfLists(String percent);

  /// No description provided for @mediaStatsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No stats yet'**
  String get mediaStatsEmptyTitle;

  /// No description provided for @mediaStatsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nobody has this title on their list on AniList.'**
  String get mediaStatsEmptyMessage;

  /// No description provided for @mediaScoreName.
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String mediaScoreName(String score);

  /// No description provided for @findPeopleAction.
  ///
  /// In en, this message translates to:
  /// **'Find people'**
  String get findPeopleAction;

  /// No description provided for @friendsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search people...'**
  String get friendsSearchHint;

  /// No description provided for @discoverPeople.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverPeople;

  /// No description provided for @pinFriends.
  ///
  /// In en, this message translates to:
  /// **'Pin friends'**
  String get pinFriends;

  /// No description provided for @pinFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick who stays in front'**
  String get pinFriendsTitle;

  /// No description provided for @friendsPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get friendsPinned;

  /// No description provided for @friendsPostedRecently.
  ///
  /// In en, this message translates to:
  /// **'Posted recently'**
  String get friendsPostedRecently;

  /// No description provided for @friendsAllByName.
  ///
  /// In en, this message translates to:
  /// **'All, A to Z'**
  String get friendsAllByName;

  /// No description provided for @friendsYours.
  ///
  /// In en, this message translates to:
  /// **'Your friends'**
  String get friendsYours;

  /// No description provided for @friendsOnAniList.
  ///
  /// In en, this message translates to:
  /// **'On AniList'**
  String get friendsOnAniList;

  /// No description provided for @peopleLikeYou.
  ///
  /// In en, this message translates to:
  /// **'People like you'**
  String get peopleLikeYou;

  /// No description provided for @peopleLikeYouHint.
  ///
  /// In en, this message translates to:
  /// **'They follow the same titles as you'**
  String get peopleLikeYouHint;

  /// No description provided for @peopleLikeYouEmpty.
  ///
  /// In en, this message translates to:
  /// **'No suggestions now. They come from the titles you are watching or reading.'**
  String get peopleLikeYouEmpty;

  /// No description provided for @titlesInCommon.
  ///
  /// In en, this message translates to:
  /// **'In common: {titles}'**
  String titlesInCommon(String titles);

  /// No description provided for @watchingTitleLine.
  ///
  /// In en, this message translates to:
  /// **'Watching {title}'**
  String watchingTitleLine(String title);

  /// No description provided for @readingTitleLine.
  ///
  /// In en, this message translates to:
  /// **'Reading {title}'**
  String readingTitleLine(String title);

  /// No description provided for @mediaTabCast.
  ///
  /// In en, this message translates to:
  /// **'Cast'**
  String get mediaTabCast;

  /// No description provided for @mediaTabSocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get mediaTabSocial;

  /// No description provided for @seeAllOf.
  ///
  /// In en, this message translates to:
  /// **'See all: {section}'**
  String seeAllOf(String section);

  /// No description provided for @voiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice language'**
  String get voiceLanguage;

  /// No description provided for @mediaStudios.
  ///
  /// In en, this message translates to:
  /// **'Studio and producers'**
  String get mediaStudios;

  /// No description provided for @mediaAuthors.
  ///
  /// In en, this message translates to:
  /// **'Authors'**
  String get mediaAuthors;

  /// No description provided for @mediaInformation.
  ///
  /// In en, this message translates to:
  /// **'More info'**
  String get mediaInformation;

  /// No description provided for @mediaEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes'**
  String get mediaEpisodes;

  /// No description provided for @mediaVolumes.
  ///
  /// In en, this message translates to:
  /// **'Volumes'**
  String get mediaVolumes;

  /// No description provided for @mediaAired.
  ///
  /// In en, this message translates to:
  /// **'Aired'**
  String get mediaAired;

  /// No description provided for @mediaPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get mediaPublished;

  /// No description provided for @dateRangeOngoing.
  ///
  /// In en, this message translates to:
  /// **'{start} – now'**
  String dateRangeOngoing(String start);

  /// No description provided for @titleRomajiShort.
  ///
  /// In en, this message translates to:
  /// **'Romaji'**
  String get titleRomajiShort;

  /// No description provided for @titleNativeShort.
  ///
  /// In en, this message translates to:
  /// **'Native'**
  String get titleNativeShort;

  /// No description provided for @minutesEach.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesEach(int count);

  /// No description provided for @trailer.
  ///
  /// In en, this message translates to:
  /// **'Trailer'**
  String get trailer;

  /// No description provided for @showAsTable.
  ///
  /// In en, this message translates to:
  /// **'Show as a table'**
  String get showAsTable;

  /// No description provided for @showAsChart.
  ///
  /// In en, this message translates to:
  /// **'Show as a chart'**
  String get showAsChart;

  /// No description provided for @castEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cast yet'**
  String get castEmptyTitle;

  /// No description provided for @castEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'AniList has no characters or staff for this title.'**
  String get castEmptyMessage;

  /// No description provided for @threadEpisode.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Episode} other{Episodes}}'**
  String threadEpisode(int count);

  /// No description provided for @threadChapter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Chapter} other{Chapters}}'**
  String threadChapter(int count);

  /// No description provided for @forumTitle.
  ///
  /// In en, this message translates to:
  /// **'Forum'**
  String get forumTitle;

  /// No description provided for @forumSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search the forum'**
  String get forumSearchHint;

  /// No description provided for @forumShowNews.
  ///
  /// In en, this message translates to:
  /// **'See new replies'**
  String get forumShowNews;

  /// No description provided for @forumEpisodes.
  ///
  /// In en, this message translates to:
  /// **'Episodes of the week'**
  String get forumEpisodes;

  /// No description provided for @forumConversations.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get forumConversations;

  /// No description provided for @forumLastReply.
  ///
  /// In en, this message translates to:
  /// **'Last reply {when}'**
  String forumLastReply(String when);

  /// No description provided for @forumReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No replies} =1{1 reply} other{{count} replies}}'**
  String forumReplies(int count);

  /// No description provided for @forumLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the forum'**
  String get forumLoadError;

  /// No description provided for @forumNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No discussion found'**
  String get forumNoMatchTitle;

  /// No description provided for @forumNoMatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Try other words or another category.'**
  String get forumNoMatchMessage;

  /// No description provided for @threadSortNewest.
  ///
  /// In en, this message translates to:
  /// **'New discussions'**
  String get threadSortNewest;

  /// No description provided for @followThread.
  ///
  /// In en, this message translates to:
  /// **'Get notified of new comments'**
  String get followThread;

  /// No description provided for @unfollowThread.
  ///
  /// In en, this message translates to:
  /// **'Stop notifications of this discussion'**
  String get unfollowThread;

  /// No description provided for @threadFollowed.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified of new comments'**
  String get threadFollowed;

  /// No description provided for @threadUnfollowed.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be notified anymore'**
  String get threadUnfollowed;

  /// No description provided for @errorFollowThread.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t change the notifications of this discussion.'**
  String get errorFollowThread;

  /// No description provided for @forumResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get forumResults;

  /// No description provided for @forumMoreReplies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{See 1 more reply} other{See {count} more replies}}'**
  String forumMoreReplies(int count);

  /// No description provided for @forumFollowedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow any discussion'**
  String get forumFollowedEmptyTitle;

  /// No description provided for @forumFollowedEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the bell in a discussion to be notified of new comments.'**
  String get forumFollowedEmptyMessage;

  /// No description provided for @commentSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get commentSortOldest;

  /// No description provided for @commentSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get commentSortNewest;

  /// No description provided for @threadOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get threadOrder;

  /// No description provided for @threadLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked: takes no new replies'**
  String get threadLocked;

  /// No description provided for @forumCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get forumCategoryAll;

  /// No description provided for @forumCategoryAnime.
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get forumCategoryAnime;

  /// No description provided for @forumCategoryManga.
  ///
  /// In en, this message translates to:
  /// **'Manga'**
  String get forumCategoryManga;

  /// No description provided for @forumCategoryReleases.
  ///
  /// In en, this message translates to:
  /// **'Episodes and chapters'**
  String get forumCategoryReleases;

  /// No description provided for @forumCategoryRecommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get forumCategoryRecommendations;

  /// No description provided for @forumCategoryNews.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get forumCategoryNews;

  /// No description provided for @forumCategoryGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get forumCategoryGeneral;

  /// No description provided for @forumCategoryLightNovels.
  ///
  /// In en, this message translates to:
  /// **'Light novels'**
  String get forumCategoryLightNovels;

  /// No description provided for @forumCategoryVisualNovels.
  ///
  /// In en, this message translates to:
  /// **'Visual novels'**
  String get forumCategoryVisualNovels;

  /// No description provided for @forumCategoryGaming.
  ///
  /// In en, this message translates to:
  /// **'Gaming'**
  String get forumCategoryGaming;

  /// No description provided for @forumCategoryMusic.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get forumCategoryMusic;

  /// No description provided for @forumCategoryForumGames.
  ///
  /// In en, this message translates to:
  /// **'Forum games'**
  String get forumCategoryForumGames;

  /// No description provided for @forumCategoryEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get forumCategoryEvents;

  /// No description provided for @forumCategoryApps.
  ///
  /// In en, this message translates to:
  /// **'AniList apps'**
  String get forumCategoryApps;

  /// No description provided for @forumCategoryListCustomisation.
  ///
  /// In en, this message translates to:
  /// **'List customisation'**
  String get forumCategoryListCustomisation;

  /// No description provided for @forumCategorySiteFeedback.
  ///
  /// In en, this message translates to:
  /// **'Site feedback'**
  String get forumCategorySiteFeedback;

  /// No description provided for @forumCategoryBugReports.
  ///
  /// In en, this message translates to:
  /// **'Bug reports'**
  String get forumCategoryBugReports;

  /// No description provided for @forumCategoryAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Site announcements'**
  String get forumCategoryAnnouncements;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @replyWriteHint.
  ///
  /// In en, this message translates to:
  /// **'Write your reply'**
  String get replyWriteHint;

  /// No description provided for @replySend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get replySend;

  /// No description provided for @replyPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get replyPreview;

  /// No description provided for @replyKeepWriting.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get replyKeepWriting;

  /// No description provided for @replyPosted.
  ///
  /// In en, this message translates to:
  /// **'Reply posted on AniList!'**
  String get replyPosted;

  /// No description provided for @signInToReply.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to reply.'**
  String get signInToReply;

  /// No description provided for @markBold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get markBold;

  /// No description provided for @markItalic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get markItalic;

  /// No description provided for @markLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get markLink;

  /// No description provided for @markSpoiler.
  ///
  /// In en, this message translates to:
  /// **'Spoiler'**
  String get markSpoiler;

  /// No description provided for @aniXForumTitle.
  ///
  /// In en, this message translates to:
  /// **'AniX forum'**
  String get aniXForumTitle;

  /// No description provided for @aniXForumLine.
  ///
  /// In en, this message translates to:
  /// **'Help make the app better'**
  String get aniXForumLine;

  /// No description provided for @aniXForumAsk.
  ///
  /// In en, this message translates to:
  /// **'What\'s missing in AniX?'**
  String get aniXForumAsk;

  /// No description provided for @aniXWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get aniXWrite;

  /// No description provided for @aniXSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get aniXSuggestions;

  /// No description provided for @aniXProblems.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get aniXProblems;

  /// No description provided for @aniXQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get aniXQuestions;

  /// No description provided for @aniXCriticisms.
  ///
  /// In en, this message translates to:
  /// **'Criticism'**
  String get aniXCriticisms;

  /// No description provided for @aniXOthers.
  ///
  /// In en, this message translates to:
  /// **'Other topics'**
  String get aniXOthers;

  /// No description provided for @aniXSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get aniXSuggestion;

  /// No description provided for @aniXProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem'**
  String get aniXProblem;

  /// No description provided for @aniXQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get aniXQuestion;

  /// No description provided for @aniXCriticism.
  ///
  /// In en, this message translates to:
  /// **'Criticism'**
  String get aniXCriticism;

  /// No description provided for @aniXOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get aniXOther;

  /// No description provided for @aniXSuggestionHint.
  ///
  /// In en, this message translates to:
  /// **'Something new or different'**
  String get aniXSuggestionHint;

  /// No description provided for @aniXProblemHint.
  ///
  /// In en, this message translates to:
  /// **'Something broken'**
  String get aniXProblemHint;

  /// No description provided for @aniXQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'How to do something'**
  String get aniXQuestionHint;

  /// No description provided for @aniXCriticismHint.
  ///
  /// In en, this message translates to:
  /// **'What isn\'t good'**
  String get aniXCriticismHint;

  /// No description provided for @aniXSuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest'**
  String get aniXSuggest;

  /// No description provided for @aniXTellProblem.
  ///
  /// In en, this message translates to:
  /// **'Report one'**
  String get aniXTellProblem;

  /// No description provided for @aniXAskQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get aniXAskQuestion;

  /// No description provided for @aniXCriticize.
  ///
  /// In en, this message translates to:
  /// **'Criticize'**
  String get aniXCriticize;

  /// No description provided for @aniXMostVotedFirst.
  ///
  /// In en, this message translates to:
  /// **'Most voted first'**
  String get aniXMostVotedFirst;

  /// No description provided for @aniXNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get aniXNewestFirst;

  /// No description provided for @aniXLatest.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get aniXLatest;

  /// No description provided for @aniXMine.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get aniXMine;

  /// No description provided for @aniXMineOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'Only this phone opens this list'**
  String get aniXMineOnlyHere;

  /// No description provided for @aniXMineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing yet} =1{1 post} other{{count} posts}}'**
  String aniXMineCount(int count);

  /// No description provided for @aniXMineNews.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing new} =1{1 with news from AniX} other{{count} with news from AniX}}'**
  String aniXMineNews(int count);

  /// No description provided for @aniXMineEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing of yours here'**
  String get aniXMineEmptyTitle;

  /// No description provided for @aniXMineEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'What you write shows in this list.'**
  String get aniXMineEmptyMessage;

  /// No description provided for @aniXEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get aniXEmptyTitle;

  /// No description provided for @aniXEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Be the first to send an idea, a question or criticism.'**
  String get aniXEmptyMessage;

  /// No description provided for @aniXEmptyTeam.
  ///
  /// In en, this message translates to:
  /// **'What you approve shows up here.'**
  String get aniXEmptyTeam;

  /// No description provided for @aniXProgressReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get aniXProgressReceived;

  /// No description provided for @aniXProgressPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get aniXProgressPlanned;

  /// No description provided for @aniXProgressStarted.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get aniXProgressStarted;

  /// No description provided for @aniXProgressDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get aniXProgressDone;

  /// No description provided for @aniXProgressDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not planned'**
  String get aniXProgressDeclined;

  /// No description provided for @aniXProgressAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get aniXProgressAnswered;

  /// No description provided for @aniXProblemReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get aniXProblemReceived;

  /// No description provided for @aniXProblemStarted.
  ///
  /// In en, this message translates to:
  /// **'Being fixed'**
  String get aniXProblemStarted;

  /// No description provided for @aniXProblemDone.
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get aniXProblemDone;

  /// No description provided for @aniXProblemDeclined.
  ///
  /// In en, this message translates to:
  /// **'Not planned'**
  String get aniXProblemDeclined;

  /// No description provided for @aniXWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get aniXWaiting;

  /// No description provided for @aniXRefused.
  ///
  /// In en, this message translates to:
  /// **'Not published'**
  String get aniXRefused;

  /// No description provided for @aniXWaitingExplanation.
  ///
  /// In en, this message translates to:
  /// **'For now only you see it. We\'ll let you know when everyone can.'**
  String get aniXWaitingExplanation;

  /// No description provided for @aniXRefusedTitle.
  ///
  /// In en, this message translates to:
  /// **'It wasn\'t published'**
  String get aniXRefusedTitle;

  /// No description provided for @aniXRefusalOffTopic.
  ///
  /// In en, this message translates to:
  /// **'This place is only about the app.'**
  String get aniXRefusalOffTopic;

  /// No description provided for @aniXRefusalDuplicate.
  ///
  /// In en, this message translates to:
  /// **'There is already one like it.'**
  String get aniXRefusalDuplicate;

  /// No description provided for @aniXRefusalOffensive.
  ///
  /// In en, this message translates to:
  /// **'It has something offensive, or spam.'**
  String get aniXRefusalOffensive;

  /// No description provided for @aniXRefusalOther.
  ///
  /// In en, this message translates to:
  /// **'It does not fit here.'**
  String get aniXRefusalOther;

  /// No description provided for @aniXTalk.
  ///
  /// In en, this message translates to:
  /// **'Talk to AniX'**
  String get aniXTalk;

  /// No description provided for @aniXAnswered.
  ///
  /// In en, this message translates to:
  /// **'AniX answered'**
  String get aniXAnswered;

  /// No description provided for @aniXReceivedTitle.
  ///
  /// In en, this message translates to:
  /// **'We got it'**
  String get aniXReceivedTitle;

  /// No description provided for @aniXReceivedMessage.
  ///
  /// In en, this message translates to:
  /// **'AniX hasn\'t answered yet. It shows here when something changes.'**
  String get aniXReceivedMessage;

  /// No description provided for @aniXWantToo.
  ///
  /// In en, this message translates to:
  /// **'Me too'**
  String get aniXWantToo;

  /// No description provided for @aniXHappensToo.
  ///
  /// In en, this message translates to:
  /// **'Happens to me too'**
  String get aniXHappensToo;

  /// No description provided for @aniXPeopleToo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{1 person too} other{{count} people too}}'**
  String aniXPeopleToo(int count);

  /// No description provided for @aniXReplies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get aniXReplies;

  /// No description provided for @aniXNoReplies.
  ///
  /// In en, this message translates to:
  /// **'Nobody else has replied yet.'**
  String get aniXNoReplies;

  /// No description provided for @aniXPrivateTalk.
  ///
  /// In en, this message translates to:
  /// **'Private conversation'**
  String get aniXPrivateTalk;

  /// No description provided for @aniXPrivateExplanation.
  ///
  /// In en, this message translates to:
  /// **'Only you and AniX see this conversation'**
  String get aniXPrivateExplanation;

  /// No description provided for @aniXMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get aniXMessage;

  /// No description provided for @aniXAskType.
  ///
  /// In en, this message translates to:
  /// **'What do you want to tell us?'**
  String get aniXAskType;

  /// No description provided for @aniXTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get aniXTitleHint;

  /// No description provided for @aniXTextHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us more'**
  String get aniXTextHint;

  /// No description provided for @aniXWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Who can see it?'**
  String get aniXWhoSees;

  /// No description provided for @aniXEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get aniXEveryone;

  /// No description provided for @aniXEveryoneHint.
  ///
  /// In en, this message translates to:
  /// **'Shows after it is approved'**
  String get aniXEveryoneHint;

  /// No description provided for @aniXOnlyAniX.
  ///
  /// In en, this message translates to:
  /// **'Only AniX'**
  String get aniXOnlyAniX;

  /// No description provided for @aniXOnlyAniXHint.
  ///
  /// In en, this message translates to:
  /// **'A private conversation'**
  String get aniXOnlyAniXHint;

  /// No description provided for @aniXSentTitle.
  ///
  /// In en, this message translates to:
  /// **'We got it!'**
  String get aniXSentTitle;

  /// No description provided for @aniXSentPublic.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees it after it is approved. We\'ll let you know when AniX answers.'**
  String get aniXSentPublic;

  /// No description provided for @aniXSentPrivate.
  ///
  /// In en, this message translates to:
  /// **'Only you and AniX see it. We\'ll let you know when it answers.'**
  String get aniXSentPrivate;

  /// No description provided for @aniXSeeMine.
  ///
  /// In en, this message translates to:
  /// **'See mine'**
  String get aniXSeeMine;

  /// No description provided for @aniXShowsAfterApproval.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees it after it is approved.'**
  String get aniXShowsAfterApproval;

  /// No description provided for @aniXReportTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s wrong?'**
  String get aniXReportTitle;

  /// No description provided for @aniXReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or advertising'**
  String get aniXReportSpam;

  /// No description provided for @aniXReportAbuse.
  ///
  /// In en, this message translates to:
  /// **'Insults or harassment'**
  String get aniXReportAbuse;

  /// No description provided for @aniXReportSpoiler.
  ///
  /// In en, this message translates to:
  /// **'Spoiler without warning'**
  String get aniXReportSpoiler;

  /// No description provided for @aniXReportOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get aniXReportOther;

  /// No description provided for @aniXReported.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get aniXReported;

  /// No description provided for @aniXBlock.
  ///
  /// In en, this message translates to:
  /// **'Block this person'**
  String get aniXBlock;

  /// No description provided for @aniXBlockHint.
  ///
  /// In en, this message translates to:
  /// **'You no longer see what they write here'**
  String get aniXBlockHint;

  /// No description provided for @aniXBlockedDone.
  ///
  /// In en, this message translates to:
  /// **'Person blocked'**
  String get aniXBlockedDone;

  /// No description provided for @aniXBlockedPeople.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get aniXBlockedPeople;

  /// No description provided for @aniXUnblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get aniXUnblock;

  /// No description provided for @aniXDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete it?'**
  String get aniXDeleteQuestion;

  /// No description provided for @aniXDeleteExplanation.
  ///
  /// In en, this message translates to:
  /// **'The replies go with it. This can\'t be undone.'**
  String get aniXDeleteExplanation;

  /// No description provided for @aniXDeleteReplyExplanation.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get aniXDeleteReplyExplanation;

  /// No description provided for @aniXDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get aniXDeleted;

  /// No description provided for @aniXErase.
  ///
  /// In en, this message translates to:
  /// **'Delete my forum data'**
  String get aniXErase;

  /// No description provided for @aniXEraseQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete everything in the forum?'**
  String get aniXEraseQuestion;

  /// No description provided for @aniXEraseExplanation.
  ///
  /// In en, this message translates to:
  /// **'What was written and voted on this phone, in AniX\'s forum, goes away, and this can\'t be undone. Your AniList account doesn\'t change.'**
  String get aniXEraseExplanation;

  /// No description provided for @aniXErased.
  ///
  /// In en, this message translates to:
  /// **'Forum data deleted'**
  String get aniXErased;

  /// No description provided for @aniXTermsMessage.
  ///
  /// In en, this message translates to:
  /// **'What you write in AniX\'s forum shows with your AniList name and picture. If it is for everyone, only after it is approved. No harassment, hate, threats, sexual content, spam or anything illegal.'**
  String get aniXTermsMessage;

  /// No description provided for @aniXKeeps.
  ///
  /// In en, this message translates to:
  /// **'What the forum keeps'**
  String get aniXKeeps;

  /// No description provided for @aniXKeepsName.
  ///
  /// In en, this message translates to:
  /// **'Your AniList name and picture'**
  String get aniXKeepsName;

  /// No description provided for @aniXKeepsPosts.
  ///
  /// In en, this message translates to:
  /// **'What you write and your votes'**
  String get aniXKeepsPosts;

  /// No description provided for @aniXKeepsNoAccess.
  ///
  /// In en, this message translates to:
  /// **'Never access to your account, nor your lists'**
  String get aniXKeepsNoAccess;

  /// No description provided for @aniXKeepsOnlyHere.
  ///
  /// In en, this message translates to:
  /// **'“Yours” only opens on this phone. If you change phones or reinstall the app, you no longer see what you wrote'**
  String get aniXKeepsOnlyHere;

  /// No description provided for @aniXKeepsErase.
  ///
  /// In en, this message translates to:
  /// **'You delete everything whenever you want, in “Yours”'**
  String get aniXKeepsErase;

  /// No description provided for @helpAndSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Help and suggestions'**
  String get helpAndSuggestions;

  /// No description provided for @helpAndSuggestionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ideas, problems and questions'**
  String get helpAndSuggestionsSubtitle;

  /// No description provided for @aniXErrorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The forum is not answering now. Try again later.'**
  String get aniXErrorUnavailable;

  /// No description provided for @aniXErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This is no longer here.'**
  String get aniXErrorNotFound;

  /// No description provided for @aniXErrorLimit.
  ///
  /// In en, this message translates to:
  /// **'You sent a lot already. Wait for AniX to see it or try again tomorrow.'**
  String get aniXErrorLimit;

  /// No description provided for @aniXErrorTooFast.
  ///
  /// In en, this message translates to:
  /// **'Too fast. Try again in a minute.'**
  String get aniXErrorTooFast;

  /// No description provided for @aniXErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'The text is too long.'**
  String get aniXErrorTooLong;

  /// No description provided for @aniXErrorBanned.
  ///
  /// In en, this message translates to:
  /// **'You can no longer write in this forum.'**
  String get aniXErrorBanned;

  /// No description provided for @aniXErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'This discussion no longer takes replies.'**
  String get aniXErrorLocked;

  /// No description provided for @aniXErrorNotOpen.
  ///
  /// In en, this message translates to:
  /// **'This was not published yet.'**
  String get aniXErrorNotOpen;

  /// No description provided for @aniXErrorKey.
  ///
  /// In en, this message translates to:
  /// **'The phone couldn\'t save what opens your posts. Try again.'**
  String get aniXErrorKey;

  /// No description provided for @aniXSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your AniList account to take part.'**
  String get aniXSignIn;

  /// No description provided for @aniXPublicKind.
  ///
  /// In en, this message translates to:
  /// **'{type, select, suggestion{Public suggestion} problem{Public problem} question{Public question} criticism{Public criticism} other{Public, other topic}}'**
  String aniXPublicKind(String type);

  /// No description provided for @aniXPrivateKind.
  ///
  /// In en, this message translates to:
  /// **'{type, select, suggestion{Private suggestion} problem{Private problem} question{Private question} criticism{Private criticism} other{Private, other topic}}'**
  String aniXPrivateKind(String type);

  /// No description provided for @aniXSeen.
  ///
  /// In en, this message translates to:
  /// **'Everyone sees it'**
  String get aniXSeen;

  /// No description provided for @aniXMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get aniXMoreOptions;

  /// No description provided for @aniXNewAnswer.
  ///
  /// In en, this message translates to:
  /// **'News from AniX'**
  String get aniXNewAnswer;

  /// No description provided for @aniXModeration.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get aniXModeration;

  /// No description provided for @aniXWaitingCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing waiting} =1{1 waiting} other{{count} waiting}}'**
  String aniXWaitingCount(int count);

  /// No description provided for @aniXWaitsForYou.
  ///
  /// In en, this message translates to:
  /// **'Something waits for you'**
  String get aniXWaitsForYou;

  /// No description provided for @aniXQueueEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get aniXQueueEmptyTitle;

  /// No description provided for @aniXQueueEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing waits for you now.'**
  String get aniXQueueEmptyMessage;

  /// No description provided for @aniXQueueNext.
  ///
  /// In en, this message translates to:
  /// **'After this one'**
  String get aniXQueueNext;

  /// No description provided for @aniXQueueReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get aniXQueueReply;

  /// No description provided for @aniXQueueIn.
  ///
  /// In en, this message translates to:
  /// **'In “{title}”'**
  String aniXQueueIn(String title);

  /// No description provided for @aniXQueueReport.
  ///
  /// In en, this message translates to:
  /// **'Reported: {reasons}'**
  String aniXQueueReport(String reasons);

  /// No description provided for @aniXApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get aniXApprove;

  /// No description provided for @aniXApproveOnly.
  ///
  /// In en, this message translates to:
  /// **'Just approve'**
  String get aniXApproveOnly;

  /// No description provided for @aniXApproveAndAnswer.
  ///
  /// In en, this message translates to:
  /// **'Approve and answer'**
  String get aniXApproveAndAnswer;

  /// No description provided for @aniXRefuse.
  ///
  /// In en, this message translates to:
  /// **'Refuse'**
  String get aniXRefuse;

  /// No description provided for @aniXRefuseTitle.
  ///
  /// In en, this message translates to:
  /// **'Why refuse it?'**
  String get aniXRefuseTitle;

  /// No description provided for @aniXRefuseExplanation.
  ///
  /// In en, this message translates to:
  /// **'The person sees the reason and can talk to AniX.'**
  String get aniXRefuseExplanation;

  /// No description provided for @aniXRefuseOffTopic.
  ///
  /// In en, this message translates to:
  /// **'Off topic'**
  String get aniXRefuseOffTopic;

  /// No description provided for @aniXRefuseDuplicate.
  ///
  /// In en, this message translates to:
  /// **'There is one like it'**
  String get aniXRefuseDuplicate;

  /// No description provided for @aniXRefuseOffensive.
  ///
  /// In en, this message translates to:
  /// **'Offensive or spam'**
  String get aniXRefuseOffensive;

  /// No description provided for @aniXRefuseOther.
  ///
  /// In en, this message translates to:
  /// **'Another reason'**
  String get aniXRefuseOther;

  /// No description provided for @aniXRefuseWrite.
  ///
  /// In en, this message translates to:
  /// **'You write it'**
  String get aniXRefuseWrite;

  /// No description provided for @aniXRefuseHint.
  ///
  /// In en, this message translates to:
  /// **'What the person will read'**
  String get aniXRefuseHint;

  /// No description provided for @aniXKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get aniXKeep;

  /// No description provided for @aniXDeleteAndBan.
  ///
  /// In en, this message translates to:
  /// **'Delete and ban the person'**
  String get aniXDeleteAndBan;

  /// No description provided for @aniXBanQuestion.
  ///
  /// In en, this message translates to:
  /// **'Ban this person?'**
  String get aniXBanQuestion;

  /// No description provided for @aniXBanExplanation.
  ///
  /// In en, this message translates to:
  /// **'This is deleted for good, the rest they wrote stops showing, and they can no longer write in AniX\'s forum.'**
  String get aniXBanExplanation;

  /// No description provided for @aniXBan.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get aniXBan;

  /// No description provided for @aniXBanned.
  ///
  /// In en, this message translates to:
  /// **'Person banned'**
  String get aniXBanned;

  /// No description provided for @aniXLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get aniXLater;

  /// No description provided for @aniXNoAnswerNeeded.
  ///
  /// In en, this message translates to:
  /// **'Needs no answer'**
  String get aniXNoAnswerNeeded;

  /// No description provided for @aniXAnswerAs.
  ///
  /// In en, this message translates to:
  /// **'Answer as AniX'**
  String get aniXAnswerAs;

  /// No description provided for @aniXProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get aniXProgress;

  /// No description provided for @aniXChangeProgress.
  ///
  /// In en, this message translates to:
  /// **'Change progress'**
  String get aniXChangeProgress;

  /// No description provided for @aniXPublishAndAnswer.
  ///
  /// In en, this message translates to:
  /// **'Publish and answer'**
  String get aniXPublishAndAnswer;

  /// No description provided for @aniXLock.
  ///
  /// In en, this message translates to:
  /// **'Close to replies'**
  String get aniXLock;

  /// No description provided for @aniXUnlock.
  ///
  /// In en, this message translates to:
  /// **'Open to replies'**
  String get aniXUnlock;

  /// No description provided for @aniXPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get aniXPublished;

  /// No description provided for @aniXRefusedDone.
  ///
  /// In en, this message translates to:
  /// **'Refused'**
  String get aniXRefusedDone;

  /// No description provided for @aniXKept.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get aniXKept;

  /// No description provided for @aniXAnswerSent.
  ///
  /// In en, this message translates to:
  /// **'Answer sent'**
  String get aniXAnswerSent;

  /// No description provided for @aniXSaved.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get aniXSaved;

  /// No description provided for @aniXPrivateWith.
  ///
  /// In en, this message translates to:
  /// **'Only {name} and AniX see this conversation'**
  String aniXPrivateWith(String name);

  /// No description provided for @aniXTeamOnly.
  ///
  /// In en, this message translates to:
  /// **'This phone speaks as AniX, so it doesn\'t write, vote or like as a person.'**
  String get aniXTeamOnly;

  /// No description provided for @aniXPaired.
  ///
  /// In en, this message translates to:
  /// **'This phone now moderates AniX\'s forum'**
  String get aniXPaired;

  /// No description provided for @aniXStopModerating.
  ///
  /// In en, this message translates to:
  /// **'Stop moderating on this phone'**
  String get aniXStopModerating;

  /// No description provided for @aniXStopExplanation.
  ///
  /// In en, this message translates to:
  /// **'Its answers stay. To moderate again you need another QR.'**
  String get aniXStopExplanation;

  /// No description provided for @aniXStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get aniXStop;

  /// No description provided for @aniXErrorCode.
  ///
  /// In en, this message translates to:
  /// **'This code no longer works. Make another one on the computer.'**
  String get aniXErrorCode;

  /// No description provided for @aniXAlertsChannel.
  ///
  /// In en, this message translates to:
  /// **'AniX forum'**
  String get aniXAlertsChannel;

  /// No description provided for @aniXAlertsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'When AniX answers what you wrote'**
  String get aniXAlertsChannelDescription;

  /// No description provided for @aniXAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Announcement'**
  String get aniXAnnouncement;

  /// No description provided for @aniXAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get aniXAnnouncements;

  /// No description provided for @aniXAnnounceAsk.
  ///
  /// In en, this message translates to:
  /// **'News to tell?'**
  String get aniXAnnounceAsk;

  /// No description provided for @aniXAnnounce.
  ///
  /// In en, this message translates to:
  /// **'Announce'**
  String get aniXAnnounce;

  /// No description provided for @aniXAnnounceNew.
  ///
  /// In en, this message translates to:
  /// **'New announcement'**
  String get aniXAnnounceNew;

  /// No description provided for @aniXAnnounceCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the announcement'**
  String get aniXAnnounceCorrect;

  /// No description provided for @aniXAnnounceNote.
  ///
  /// In en, this message translates to:
  /// **'One language is enough. Everyone who uses the app gets a notification.'**
  String get aniXAnnounceNote;

  /// No description provided for @aniXAnnounceCorrectNote.
  ///
  /// In en, this message translates to:
  /// **'Nobody is notified again.'**
  String get aniXAnnounceCorrectNote;

  /// No description provided for @aniXAnnounceMissing.
  ///
  /// In en, this message translates to:
  /// **'The title or the text is missing in {language}.'**
  String aniXAnnounceMissing(String language);

  /// No description provided for @aniXAnnouncePublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get aniXAnnouncePublish;

  /// No description provided for @aniXAnnounced.
  ///
  /// In en, this message translates to:
  /// **'Announcement published'**
  String get aniXAnnounced;

  /// No description provided for @aniXAnnouncementsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No announcements yet'**
  String get aniXAnnouncementsEmpty;

  /// No description provided for @aniXAnnouncementsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'News about the app show up here.'**
  String get aniXAnnouncementsEmptyMessage;

  /// No description provided for @aniXAnnouncementsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the announcements'**
  String get aniXAnnouncementsError;

  /// No description provided for @aniXDeleteAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'It goes away for everyone and can\'t be undone.'**
  String get aniXDeleteAnnouncement;

  /// No description provided for @aniXAnnouncementsChannel.
  ///
  /// In en, this message translates to:
  /// **'AniX announcements'**
  String get aniXAnnouncementsChannel;

  /// No description provided for @aniXAnnouncementsChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'News about the app, now and then'**
  String get aniXAnnouncementsChannelDescription;

  /// No description provided for @notifAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'AniX announcements'**
  String get notifAnnouncements;

  /// No description provided for @notifAnnouncementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'News about the app'**
  String get notifAnnouncementsSubtitle;

  /// No description provided for @aniXGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'This forum is about the app'**
  String get aniXGuideTitle;

  /// No description provided for @aniXGuideMessage.
  ///
  /// In en, this message translates to:
  /// **'The one about anime and manga is AniList\'s, next to it.'**
  String get aniXGuideMessage;

  /// No description provided for @aniXGuideWrite.
  ///
  /// In en, this message translates to:
  /// **'Write'**
  String get aniXGuideWrite;

  /// No description provided for @aniXGuideWriteMessage.
  ///
  /// In en, this message translates to:
  /// **'A suggestion, a problem, a question or criticism.'**
  String get aniXGuideWriteMessage;

  /// No description provided for @aniXGuideVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get aniXGuideVote;

  /// No description provided for @aniXGuideVoteMessage.
  ///
  /// In en, this message translates to:
  /// **'The most voted suggestions come first.'**
  String get aniXGuideVoteMessage;

  /// No description provided for @aniXGuideAnswer.
  ///
  /// In en, this message translates to:
  /// **'Get an answer'**
  String get aniXGuideAnswer;

  /// No description provided for @aniXGuideAnswerMessage.
  ///
  /// In en, this message translates to:
  /// **'AniX answers here and notifies your phone.'**
  String get aniXGuideAnswerMessage;

  /// No description provided for @hoursCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String hoursCount(int count);

  /// No description provided for @minutesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesCount(int count);

  /// No description provided for @chaptersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter} other{{count} chapters}}'**
  String chaptersCount(int count);

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String monthsCount(int count);

  /// No description provided for @yearsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String yearsCount(int count);

  /// No description provided for @amountInSpan.
  ///
  /// In en, this message translates to:
  /// **'{amount} in {span}'**
  String amountInSpan(String amount, String span);

  /// No description provided for @meanOf.
  ///
  /// In en, this message translates to:
  /// **'Mean {score}'**
  String meanOf(String score);

  /// No description provided for @sinceDate.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String sinceDate(String date);

  /// No description provided for @noFinishDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noFinishDate;

  /// No description provided for @listEpisodesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode remaining} other{{count} episodes remaining}}'**
  String listEpisodesRemaining(int count);

  /// No description provided for @listHoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour remaining} other{{count} hours remaining}}'**
  String listHoursRemaining(int count);

  /// No description provided for @listHoursToWatch.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour to watch} other{{count} hours to watch}}'**
  String listHoursToWatch(int count);

  /// No description provided for @listHoursToFinish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour to finish} other{{count} hours to finish}}'**
  String listHoursToFinish(int count);

  /// No description provided for @listHoursWatched.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour watched} other{{count} hours watched}}'**
  String listHoursWatched(int count);

  /// No description provided for @listEpisodeOf.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode} of {total}'**
  String listEpisodeOf(String episode, int total);

  /// No description provided for @listChapterOf.
  ///
  /// In en, this message translates to:
  /// **'Chapter {chapter} of {total}'**
  String listChapterOf(String chapter, int total);

  /// No description provided for @listEpisode.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode}'**
  String listEpisode(String episode);

  /// No description provided for @listChapter.
  ///
  /// In en, this message translates to:
  /// **'Chapter {chapter}'**
  String listChapter(String chapter);

  /// No description provided for @listEpisodesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode left} other{{count} episodes left}}'**
  String listEpisodesLeft(int count);

  /// No description provided for @listChaptersLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 chapter left} other{{count} chapters left}}'**
  String listChaptersLeft(int count);

  /// No description provided for @listNextToday.
  ///
  /// In en, this message translates to:
  /// **'Next today at {time}'**
  String listNextToday(String time);

  /// No description provided for @listNextInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Next tomorrow} other{Next in {days} days}}'**
  String listNextInDays(int days);

  /// No description provided for @listNextInWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Next in 1 week} other{Next in {weeks} weeks}}'**
  String listNextInWeeks(int weeks);

  /// No description provided for @listBestPickToday.
  ///
  /// In en, this message translates to:
  /// **'Your best pick today'**
  String get listBestPickToday;

  /// No description provided for @listNumberOf.
  ///
  /// In en, this message translates to:
  /// **'{number} of {total}'**
  String listNumberOf(String number, int total);

  /// No description provided for @listEpisodeShort.
  ///
  /// In en, this message translates to:
  /// **'Ep {number}'**
  String listEpisodeShort(String number);

  /// No description provided for @listChapterShort.
  ///
  /// In en, this message translates to:
  /// **'Ch {number}'**
  String listChapterShort(String number);

  /// No description provided for @listEpisodesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} ep'**
  String listEpisodesShort(int count);

  /// No description provided for @listChaptersShort.
  ///
  /// In en, this message translates to:
  /// **'{count} ch'**
  String listChaptersShort(int count);

  /// No description provided for @listSoon.
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get listSoon;

  /// No description provided for @listDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get listDone;

  /// No description provided for @listComesToday.
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String listComesToday(String time);

  /// No description provided for @listComesInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{tomorrow} other{in {days} days}}'**
  String listComesInDays(int days);

  /// No description provided for @listComesInWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{in 1 week} other{in {weeks} weeks}}'**
  String listComesInWeeks(int weeks);

  /// No description provided for @listStarted.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get listStarted;

  /// No description provided for @listYourLists.
  ///
  /// In en, this message translates to:
  /// **'Your lists'**
  String get listYourLists;

  /// No description provided for @friendsLists.
  ///
  /// In en, this message translates to:
  /// **'Friends\' lists'**
  String get friendsLists;

  /// No description provided for @friendsListsHint.
  ///
  /// In en, this message translates to:
  /// **'What they\'re watching now'**
  String get friendsListsHint;

  /// No description provided for @friendsSearchAniList.
  ///
  /// In en, this message translates to:
  /// **'Search AniList for \"{name}\"'**
  String friendsSearchAniList(String name);

  /// No description provided for @friendsNoneFound.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow anyone by that name.'**
  String get friendsNoneFound;

  /// No description provided for @friendsListsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow anyone yet'**
  String get friendsListsEmptyTitle;

  /// No description provided for @friendsListsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'The lists of the people you follow show up here.'**
  String get friendsListsEmptyMessage;

  /// No description provided for @inCommonWith.
  ///
  /// In en, this message translates to:
  /// **'{count} in common with {name}'**
  String inCommonWith(int count, String name);

  /// No description provided for @onYourListAs.
  ///
  /// In en, this message translates to:
  /// **'On your list: {status}'**
  String onYourListAs(String status);

  /// No description provided for @listStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Stopped at {number}'**
  String listStoppedAt(int number);

  /// No description provided for @listStoppedAtOf.
  ///
  /// In en, this message translates to:
  /// **'Stopped at {number} of {total}'**
  String listStoppedAtOf(int number, int total);

  /// No description provided for @addToPlanningHint.
  ///
  /// In en, this message translates to:
  /// **'Add {title} to Planning'**
  String addToPlanningHint(String title);

  /// No description provided for @sheetAllWatched.
  ///
  /// In en, this message translates to:
  /// **'All watched'**
  String get sheetAllWatched;

  /// No description provided for @sheetAllRead.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get sheetAllRead;

  /// No description provided for @sheetFinishedOn.
  ///
  /// In en, this message translates to:
  /// **'Finished {date}'**
  String sheetFinishedOn(String date);

  /// No description provided for @sheetDragToScore.
  ///
  /// In en, this message translates to:
  /// **'Drag to give a score'**
  String get sheetDragToScore;

  /// No description provided for @sheetSameScoreAs.
  ///
  /// In en, this message translates to:
  /// **'Same as {title}'**
  String sheetSameScoreAs(String title);

  /// No description provided for @sheetFirstWithScore.
  ///
  /// In en, this message translates to:
  /// **'The first with this score'**
  String get sheetFirstWithScore;

  /// No description provided for @sheetFirstScore.
  ///
  /// In en, this message translates to:
  /// **'Your first score'**
  String get sheetFirstScore;

  /// No description provided for @sheetCompare.
  ///
  /// In en, this message translates to:
  /// **'Not sure? Compare'**
  String get sheetCompare;

  /// No description provided for @sheetScoreByCategory.
  ///
  /// In en, this message translates to:
  /// **'Score by category'**
  String get sheetScoreByCategory;

  /// No description provided for @sheetMore.
  ///
  /// In en, this message translates to:
  /// **'Dates, notes and more'**
  String get sheetMore;

  /// No description provided for @sheetTapToRemove.
  ///
  /// In en, this message translates to:
  /// **'Tap again to remove'**
  String get sheetTapToRemove;

  /// No description provided for @duelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which did you like more?'**
  String get duelQuestion;

  /// No description provided for @duelSame.
  ///
  /// In en, this message translates to:
  /// **'About the same'**
  String get duelSame;

  /// No description provided for @duelBetween.
  ///
  /// In en, this message translates to:
  /// **'Between {below} and {above}'**
  String duelBetween(String below, String above);

  /// No description provided for @duelLevel.
  ///
  /// In en, this message translates to:
  /// **'Level with {title}'**
  String duelLevel(String title);

  /// No description provided for @duelBest.
  ///
  /// In en, this message translates to:
  /// **'Above {title}, your best so far'**
  String duelBest(String title);

  /// No description provided for @duelLowest.
  ///
  /// In en, this message translates to:
  /// **'Below {title}, your lowest so far'**
  String duelLowest(String title);

  /// No description provided for @duelUse.
  ///
  /// In en, this message translates to:
  /// **'Use {score}'**
  String duelUse(String score);

  /// No description provided for @duelAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get duelAgain;

  /// No description provided for @momentToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} episode to go} other{{amount} episodes to go}}'**
  String momentToGo(int count, String amount);

  /// No description provided for @momentChaptersToGo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{amount} chapter to go} other{{amount} chapters to go}}'**
  String momentChaptersToGo(int count, String amount);

  /// No description provided for @momentReached.
  ///
  /// In en, this message translates to:
  /// **'You made it'**
  String get momentReached;

  /// No description provided for @momentToFinish.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 episode to finish} other{{count} episodes to finish}}'**
  String momentToFinish(int count);

  /// No description provided for @momentFinished.
  ///
  /// In en, this message translates to:
  /// **'You finished'**
  String get momentFinished;

  /// No description provided for @momentRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember this one?'**
  String get momentRemember;

  /// No description provided for @momentStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Episode {episode}, {title}'**
  String momentStoppedAt(String title, int episode);

  /// No description provided for @momentWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back to'**
  String get momentWelcomeBack;

  /// No description provided for @momentLastMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You finished 1 title} other{You finished {count} titles}}'**
  String momentLastMonth(int count);

  /// No description provided for @momentInMonth.
  ///
  /// In en, this message translates to:
  /// **'in {month}'**
  String momentInMonth(String month);

  /// No description provided for @momentHoursInAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour in all} other{{count} hours in all}}'**
  String momentHoursInAll(int count);

  /// No description provided for @momentAnniversary.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{One year ago, you finished} other{{years} years ago, you finished}}'**
  String momentAnniversary(int years);

  /// No description provided for @momentLastTitle.
  ///
  /// In en, this message translates to:
  /// **'Almost out of anime'**
  String get momentLastTitle;

  /// No description provided for @momentPlanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 title waiting in {list}} other{{count} titles waiting in {list}}}'**
  String momentPlanned(int count, String list);

  /// No description provided for @stateNothingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Nothing in progress'**
  String get stateNothingInProgress;

  /// No description provided for @stateStartPlanned.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pick up the title you planned.} other{Pick up one of your {count} planned titles.}}'**
  String stateStartPlanned(int count);

  /// No description provided for @stateSeeAllPlanned.
  ///
  /// In en, this message translates to:
  /// **'See all {count} planned'**
  String stateSeeAllPlanned(int count);

  /// No description provided for @stateFindToWatch.
  ///
  /// In en, this message translates to:
  /// **'Find something to watch in Explore.'**
  String get stateFindToWatch;

  /// No description provided for @stateFindToRead.
  ///
  /// In en, this message translates to:
  /// **'Find something to read in Explore.'**
  String get stateFindToRead;

  /// No description provided for @stateNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get stateNothingPlanned;

  /// No description provided for @stateNothingPlannedBody.
  ///
  /// In en, this message translates to:
  /// **'Save titles in Explore to start later.'**
  String get stateNothingPlannedBody;

  /// No description provided for @stateNothingFinished.
  ///
  /// In en, this message translates to:
  /// **'Nothing finished yet'**
  String get stateNothingFinished;

  /// No description provided for @stateNothingFinishedBody.
  ///
  /// In en, this message translates to:
  /// **'What you finish comes here, with the time it took.'**
  String get stateNothingFinishedBody;

  /// No description provided for @stateNothingPaused.
  ///
  /// In en, this message translates to:
  /// **'Nothing on hold'**
  String get stateNothingPaused;

  /// No description provided for @stateNothingPausedBody.
  ///
  /// In en, this message translates to:
  /// **'What you pause waits here, where you stopped.'**
  String get stateNothingPausedBody;

  /// No description provided for @stateNothingDropped.
  ///
  /// In en, this message translates to:
  /// **'Nothing dropped'**
  String get stateNothingDropped;

  /// No description provided for @stateNothingDroppedBody.
  ///
  /// In en, this message translates to:
  /// **'What you give up on stays here.'**
  String get stateNothingDroppedBody;

  /// No description provided for @stateListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get stateListEmpty;

  /// No description provided for @stateListEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Find something in Explore, or bring your list from MyAnimeList.'**
  String get stateListEmptyBody;

  /// No description provided for @stateNotOnList.
  ///
  /// In en, this message translates to:
  /// **'Not on your list'**
  String get stateNotOnList;

  /// No description provided for @stateSearchInExplore.
  ///
  /// In en, this message translates to:
  /// **'Search in Explore'**
  String get stateSearchInExplore;

  /// No description provided for @stateNothingIn.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {list}'**
  String stateNothingIn(String list);

  /// No description provided for @stateFoundIn.
  ///
  /// In en, this message translates to:
  /// **'In {list}'**
  String stateFoundIn(String list);

  /// No description provided for @stateNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No title matches'**
  String get stateNoMatch;

  /// No description provided for @stateNoMatchBody.
  ///
  /// In en, this message translates to:
  /// **'Remove a filter to see more titles.'**
  String get stateNoMatchBody;

  /// No description provided for @stateLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your list'**
  String get stateLoadError;

  /// No description provided for @stateOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Check your connection and try again.'**
  String get stateOffline;

  /// No description provided for @stateAniListDown.
  ///
  /// In en, this message translates to:
  /// **'AniList is not answering right now.'**
  String get stateAniListDown;

  /// No description provided for @stateAniListDownMine.
  ///
  /// In en, this message translates to:
  /// **'AniList is not answering right now. Your list is safe there.'**
  String get stateAniListDownMine;

  /// No description provided for @stateUpdating.
  ///
  /// In en, this message translates to:
  /// **'Updating…'**
  String get stateUpdating;

  /// No description provided for @stateSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Your lists live here'**
  String get stateSignedOut;

  /// No description provided for @stateSignedOutBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in with AniList to keep track of what you watch and read.'**
  String get stateSignedOutBody;

  /// No description provided for @newsTag.
  ///
  /// In en, this message translates to:
  /// **'AniX updated'**
  String get newsTag;

  /// No description provided for @newsRework.
  ///
  /// In en, this message translates to:
  /// **'A new AniX'**
  String get newsRework;

  /// No description provided for @newsReworkMessage.
  ///
  /// In en, this message translates to:
  /// **'List rework done. Explore, Feed and Profile are next.'**
  String get newsReworkMessage;

  /// No description provided for @newsList.
  ///
  /// In en, this message translates to:
  /// **'Your List, all new'**
  String get newsList;

  /// No description provided for @newsListMessage.
  ///
  /// In en, this message translates to:
  /// **'Fewer boxes, more covers.'**
  String get newsListMessage;

  /// No description provided for @newsDuel.
  ///
  /// In en, this message translates to:
  /// **'Not sure of the score?'**
  String get newsDuel;

  /// No description provided for @newsDuelMessage.
  ///
  /// In en, this message translates to:
  /// **'Compare two titles and find it.'**
  String get newsDuelMessage;

  /// No description provided for @newsAniXForum.
  ///
  /// In en, this message translates to:
  /// **'Talk to AniX'**
  String get newsAniXForum;

  /// No description provided for @newsAniXForumMessage.
  ///
  /// In en, this message translates to:
  /// **'Suggest, report a problem, tell us what you think.'**
  String get newsAniXForumMessage;

  /// No description provided for @newsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get newsStart;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
