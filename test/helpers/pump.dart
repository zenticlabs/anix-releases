import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_stats_tab_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget wrapScrollableCard(
  Widget child, {
  double textScale = 1.0,
  double width = 360,
}) {
  return MaterialApp(
    theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 820),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: width - 32, child: child),
        ),
      ),
    ),
  );
}

/// Every card of a profile's Stats tab laid out at once, to go inside
/// [wrapScrollableCard].
Widget profileStatsCards({
  required UserProfile profile,
  required MediaType statsType,
  required List<MediaListEntry> entries,
  ValueChanged<Media>? onTapMedia,
}) => Builder(
  builder: (context) => CustomScrollView(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    slivers: buildProfileStatsSlivers(
      context: context,
      profile: profile,
      statsType: statsType,
      onChangeStatsType: (_) {},
      entries: entries,
      onTapMedia: onTapMedia,
    ),
  ),
);

Widget wrapCardForTest({
  required Widget child,
  double width = 360,
  double textScale = 1.0,
}) {
  return MaterialApp(
    theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 780),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width - 32, child: child),
        ),
      ),
    ),
  );
}

/// Puts what `AppRoutes` and the sheets read from context above [child]
/// (usually the test's `MaterialApp`), for widget tests that navigate.
/// Pass only what the tested flow needs; like the app, nothing listens.
Widget withProviders({
  required Widget child,
  AuthViewModel? authViewModel,
  MediaRepository? mediaRepository,
  UserRepository? userRepository,
  ReviewRepository? reviewRepository,
  CreditRepository? creditRepository,
  MalImportRepository? malImportRepository,
  MyListViewModel? myListViewModel,
  ProfileViewModel? profileViewModel,
  NotificationsViewModel? notificationsViewModel,
  DiscoverViewModel? discoverViewModel,
  AccountOptionsViewModel? accountOptionsViewModel,
  AniXForumRepository? aniXForumRepository,
  AniXForumViewModel? aniXForumViewModel,
}) {
  return MultiProvider(
    providers: [
      if (authViewModel != null)
        InheritedProvider<AuthViewModel>.value(value: authViewModel),
      if (mediaRepository != null)
        Provider<MediaRepository>.value(value: mediaRepository),
      if (userRepository != null)
        Provider<UserRepository>.value(value: userRepository),
      if (reviewRepository != null)
        Provider<ReviewRepository>.value(value: reviewRepository),
      if (creditRepository != null)
        Provider<CreditRepository>.value(value: creditRepository),
      if (malImportRepository != null)
        Provider<MalImportRepository>.value(value: malImportRepository),
      if (myListViewModel != null)
        InheritedProvider<MyListViewModel>.value(value: myListViewModel),
      if (profileViewModel != null)
        InheritedProvider<ProfileViewModel>.value(value: profileViewModel),
      if (notificationsViewModel != null)
        InheritedProvider<NotificationsViewModel>.value(
          value: notificationsViewModel,
        ),
      if (discoverViewModel != null)
        InheritedProvider<DiscoverViewModel>.value(value: discoverViewModel),
      if (aniXForumRepository != null)
        Provider<AniXForumRepository>.value(value: aniXForumRepository),
      if (aniXForumViewModel != null)
        InheritedProvider<AniXForumViewModel>.value(value: aniXForumViewModel),
      if (accountOptionsViewModel != null)
        InheritedProvider<AccountOptionsViewModel>.value(
          value: accountOptionsViewModel,
        ),
    ],
    child: child,
  );
}

/// Runs the real app (which follows the device locale) in Portuguese, the
/// language most widget tests assert on.
void usePortugueseLocale(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('pt', 'BR')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}
