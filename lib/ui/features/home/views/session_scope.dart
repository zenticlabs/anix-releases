import 'package:anix/ui/features/anix_forum/view_models/anix_forum_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/forum/view_models/forum_home_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moment_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/list_moves.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/series_groups_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// Provides the ViewModels that live as long as one session (signed-in user
/// or guest): the shell tabs, whose list/profile/notifications state pushed
/// screens also share.
///
/// `AniXApp` puts it in `MaterialApp.builder`, above the navigator, so every
/// route can `context.read` them, and re-keys it when the account changes,
/// which disposes them. They are created lazily on first read.
///
/// Providers here only inject: they don't listen (`InheritedProvider`, not
/// `ChangeNotifierProvider`), so a ViewModel may notify while a screen is
/// building. Widgets listen with `ListenableBuilder`; don't `context.watch`.
class SessionScope extends StatelessWidget {
  const SessionScope({super.key, required this.child});

  final Widget child;

  static void _dispose(BuildContext _, ChangeNotifier viewModel) =>
      viewModel.dispose();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        InheritedProvider<MyListViewModel>(
          dispose: _dispose,
          create: (context) => MyListViewModel(
            mediaRepository: context.read(),
            authViewModel: context.read(),
            preferences: context.read(),
          ),
        ),
        InheritedProvider<ListMoves>(
          dispose: _dispose,
          create: (context) => ListMoves(context.read()),
        ),
        InheritedProvider<ListMomentViewModel>(
          dispose: _dispose,
          create: (context) =>
              ListMomentViewModel(context.read(), preferences: context.read()),
        ),
        InheritedProvider<SeriesGroupsViewModel>(
          dispose: _dispose,
          create: (context) => SeriesGroupsViewModel(
            list: context.read(),
            mediaRepository: context.read(),
            authViewModel: context.read(),
            preferences: context.read(),
          ),
        ),
        InheritedProvider<DiscoverViewModel>(
          dispose: _dispose,
          create: (context) => DiscoverViewModel(
            mediaRepository: context.read(),
            searchHistoryRepository: context.read(),
          ),
        ),
        InheritedProvider<FeedViewModel>(
          dispose: _dispose,
          create: (context) => FeedViewModel(
            userRepository: context.read(),
            mediaRepository: context.read(),
            authViewModel: context.read(),
            feedPreferences: context.read(),
          ),
        ),
        InheritedProvider<ForumHomeViewModel>(
          dispose: _dispose,
          create: (context) => ForumHomeViewModel(
            repository: context.read(),
            preferences: context.read(),
          ),
        ),
        InheritedProvider<ProfileViewModel>(
          dispose: _dispose,
          create: (context) => ProfileViewModel(
            userRepository: context.read(),
            authViewModel: context.read(),
          ),
        ),
        InheritedProvider<AniXForumViewModel>(
          dispose: _dispose,
          create: (context) => AniXForumViewModel(
            repository: context.read(),
            authViewModel: context.read(),
            profileViewModel: context.read(),
          ),
        ),
        InheritedProvider<NotificationsViewModel>(
          dispose: _dispose,
          create: (context) => NotificationsViewModel(
            notificationRepository: context.read(),
            authViewModel: context.read(),
          ),
        ),
        InheritedProvider<AccountOptionsViewModel>(
          dispose: _dispose,
          create: (context) => AccountOptionsViewModel(
            repository: context.read(),
            authViewModel: context.read(),
          ),
        ),
        InheritedProvider<PhoneNotificationsViewModel>(
          dispose: _dispose,
          create: (context) => PhoneNotificationsViewModel(
            repository: context.read(),
            myListViewModel: context.read(),
            notificationsViewModel: context.read(),
          ),
        ),
        InheritedProvider<WelcomeViewModel>(
          dispose: _dispose,
          create: (context) => WelcomeViewModel(
            authViewModel: context.read(),
            myListViewModel: context.read(),
            notificationsViewModel: context.read(),
            phoneNotificationsViewModel: context.read(),
          ),
        ),
      ],
      child: child,
    );
  }
}
