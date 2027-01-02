import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/account_options_repository.dart';
import 'package:anix/data/repositories/anix_forum_repository.dart';
import 'package:anix/data/repositories/app_update_repository.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/repositories/credit_repository.dart';
import 'package:anix/data/repositories/feed_preferences_repository.dart';
import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/data/repositories/list_preferences_repository.dart';
import 'package:anix/data/repositories/mal_import_repository.dart';
import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/data/repositories/notification_repository.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/data/repositories/review_repository.dart';
import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/repositories/share_card_repository.dart';
import 'package:anix/data/repositories/streaming_link_repository.dart';
import 'package:anix/data/repositories/user_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/anix_forum_service.dart';
import 'package:anix/data/services/app_update_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/data/services/image_share_service.dart';
import 'package:anix/data/services/link_redirect_service.dart';
import 'package:anix/data/services/saved_response_store.dart';
import 'package:anix/phone_notifications_background.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/keyboard_dismiss_unfocus.dart';
import 'package:anix/ui/core/widgets/rate_limit_notice.dart';
import 'package:anix/ui/features/app_update/view_models/app_update_view_model.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/home/views/main_shell_view.dart';
import 'package:anix/ui/features/home/views/session_scope.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AniXApp extends StatefulWidget {
  const AniXApp({
    super.key,
    this.authRepositoryOverride,
    this.mediaRepositoryOverride,
    this.userRepositoryOverride,
    this.notificationRepositoryOverride,
    this.malImportRepositoryOverride,
    this.appUpdateRepositoryOverride,
    this.forceAppearanceSetupOnLaunch,
  });

  final AuthRepository? authRepositoryOverride;
  final MediaRepository? mediaRepositoryOverride;
  final UserRepository? userRepositoryOverride;
  final NotificationRepository? notificationRepositoryOverride;
  final MalImportRepository? malImportRepositoryOverride;
  final AppUpdateRepository? appUpdateRepositoryOverride;
  final bool? forceAppearanceSetupOnLaunch;

  @override
  State<AniXApp> createState() => _AniXAppState();
}

class _AniXAppState extends State<AniXApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final AniListGraphqlService _graphqlService;
  late final AuthStorageService _storageService;
  late final AuthRepository _authRepository;
  late final MediaRepository _mediaRepository;
  late final UserRepository _userRepository;
  late final ReviewRepository _reviewRepository;
  late final ForumRepository _forumRepository;
  late final AniXForumRepository _aniXForumRepository;
  late final CreditRepository _creditRepository;
  late final StreamingLinkRepository _streamingLinkRepository;
  late final AccountOptionsRepository _accountOptionsRepository;
  late final NotificationRepository _notificationRepository;
  late final MalImportRepository _malImportRepository;
  late final SearchHistoryRepository _searchHistoryRepository;
  late final ListPreferencesRepository _listPreferencesRepository;
  late final ShareCardRepository _shareCardRepository;
  late final FeedPreferencesRepository _feedPreferencesRepository;
  late final PhoneNotificationRepository _phoneNotificationRepository;
  late final AuthViewModel _authViewModel;
  late final AppUpdateViewModel _appUpdateViewModel;
  String? _lastRootIdentity;

  @override
  void initState() {
    super.initState();
    _graphqlService = AniListGraphqlService(
      savedResponses: SavedResponseStore(),
    );
    _storageService = AuthStorageService();
    _accountOptionsRepository = AccountOptionsRepository(
      graphqlService: _graphqlService,
      storage: _storageService,
    );
    _authRepository =
        widget.authRepositoryOverride ??
        AuthRepository(
          graphqlService: _graphqlService,
          storageService: _storageService,
          accountOptions: _accountOptionsRepository,
        );
    _mediaRepository =
        widget.mediaRepositoryOverride ??
        MediaRepository(
          graphqlService: _graphqlService,
          accountOptions: _accountOptionsRepository,
        );
    _userRepository =
        widget.userRepositoryOverride ??
        UserRepository(
          graphqlService: _graphqlService,
          mediaRepository: _mediaRepository,
          accountOptions: _accountOptionsRepository,
        );
    _reviewRepository = ReviewRepository(graphqlService: _graphqlService);
    _aniXForumRepository = AniXForumRepository(
      service: AniXForumService(),
      storage: _storageService,
    );
    _forumRepository = ForumRepository(
      graphqlService: _graphqlService,
      accountOptions: _accountOptionsRepository,
    );
    _creditRepository = CreditRepository(
      graphqlService: _graphqlService,
      accountOptions: _accountOptionsRepository,
    );
    _streamingLinkRepository = StreamingLinkRepository(
      service: LinkRedirectService(),
    );
    _notificationRepository =
        widget.notificationRepositoryOverride ??
        NotificationRepository(
          graphqlService: _graphqlService,
          accountOptions: _accountOptionsRepository,
        );
    _malImportRepository =
        widget.malImportRepositoryOverride ??
        MalImportRepository(graphqlService: _graphqlService);
    _searchHistoryRepository = SearchHistoryRepository(
      storage: _storageService,
    );
    _listPreferencesRepository = ListPreferencesRepository(
      storage: _storageService,
    );
    _feedPreferencesRepository = FeedPreferencesRepository(
      storage: _storageService,
    );
    _shareCardRepository = ShareCardRepository(
      storage: _storageService,
      shareService: ImageShareService(),
    );
    _phoneNotificationRepository = createPhoneNotificationRepository(
      graphqlService: _graphqlService,
      storage: _storageService,
      forumRepository: _aniXForumRepository,
    );
    _authViewModel = AuthViewModel(
      authRepository: _authRepository,
      forceAppearanceSetupOnLaunch:
          widget.forceAppearanceSetupOnLaunch ??
          AppConfig.forceAppearanceSetupOnLaunch,
    );
    _appUpdateViewModel = AppUpdateViewModel(
      repository:
          widget.appUpdateRepositoryOverride ??
          AppUpdateRepository(service: AppUpdateService()),
    );
    _authViewModel.addListener(_handleAuthRootChange);
    _authViewModel.initialize();
    WidgetsBinding.instance.addObserver(this);
  }

  /// The language may have been changed in Android's app settings.
  @override
  void didChangeLocales(List<Locale>? locales) {
    _authViewModel.syncLanguage();
  }

  /// Out of sight, the app gives back the memory of the pictures it kept, the
  /// first thing Android closes an app for. Flutter drops them too, but the
  /// graphics memory only goes back with the next frame, and none comes
  /// without asking: some 100 MB stayed.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused) return;
    PaintingBinding.instance.imageCache.clear();
    WidgetsBinding.instance.scheduleForcedFrame();
  }

  String _rootIdentityFor(AuthSession session) =>
      '${session.canEnterApp}_${session.username}_${session.isAuthenticated}_${session.isGuest}';

  void _handleAuthRootChange() {
    if (!_authViewModel.isInitialized) return;
    final nextIdentity = _rootIdentityFor(_authViewModel.session);
    if (_lastRootIdentity != null && _lastRootIdentity != nextIdentity) {
      // Clear any pushed detail/profile/duo routes whose ViewModels belong to the replaced shell.
      _navigatorKey.currentState?.popUntil((route) => route.isFirst);
    }
    _lastRootIdentity = nextIdentity;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _authViewModel.removeListener(_handleAuthRootChange);
    _authViewModel.dispose();
    _appUpdateViewModel.dispose();
    if (widget.malImportRepositoryOverride == null) {
      _malImportRepository.close();
    }
    _streamingLinkRepository.close();
    _aniXForumRepository.close();
    _graphqlService.close();
    super.dispose();
  }

  /// Whether the main tabs are on top (nothing pushed over them).
  bool _isShowingTabs() =>
      _authViewModel.session.canEnterApp &&
      !(_navigatorKey.currentState?.canPop() ?? false);

  /// Changes whenever the account behind the app changes; re-keys the
  /// session-scoped ViewModels and the shell.
  String get _sessionKey {
    final session = _authViewModel.session;
    return '${session.username}_${session.isAuthenticated}_${session.isGuest}'
        '_${_authViewModel.dataRevision}';
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: _authRepository),
        Provider<MediaRepository>.value(value: _mediaRepository),
        Provider<UserRepository>.value(value: _userRepository),
        Provider<ReviewRepository>.value(value: _reviewRepository),
        Provider<ForumRepository>.value(value: _forumRepository),
        Provider<AniXForumRepository>.value(value: _aniXForumRepository),
        Provider<CreditRepository>.value(value: _creditRepository),
        Provider<StreamingLinkRepository>.value(
          value: _streamingLinkRepository,
        ),
        Provider<AccountOptionsRepository>.value(
          value: _accountOptionsRepository,
        ),
        Provider<NotificationRepository>.value(value: _notificationRepository),
        Provider<MalImportRepository>.value(value: _malImportRepository),
        Provider<SearchHistoryRepository>.value(
          value: _searchHistoryRepository,
        ),
        Provider<ListPreferencesRepository>.value(
          value: _listPreferencesRepository,
        ),
        Provider<FeedPreferencesRepository>.value(
          value: _feedPreferencesRepository,
        ),
        Provider<ShareCardRepository>.value(value: _shareCardRepository),
        Provider<PhoneNotificationRepository>.value(
          value: _phoneNotificationRepository,
        ),
        InheritedProvider<AuthViewModel>.value(value: _authViewModel),
        InheritedProvider<AppUpdateViewModel>.value(value: _appUpdateViewModel),
      ],
      child: ListenableBuilder(
        listenable: _authViewModel,
        builder: (context, _) {
          final session = _authViewModel.session;
          return MaterialApp(
            navigatorKey: _navigatorKey,
            title: AppConfig.appFullTitle,
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: session.language.locale,
            theme: AppTheme.dark,
            builder: (context, child) => KeyboardDismissUnfocus(
              child: SessionScope(
                key: ValueKey(_sessionKey),
                child: RateLimitNotice(
                  waitingUntil: _graphqlService.waitingUntil,
                  isOverNavigationBar: _isShowingTabs,
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
            home: !_authViewModel.isInitialized
                // Too short for a spinner, which would only flash.
                ? const Scaffold(backgroundColor: AppTheme.amoledBlack)
                : !session.canEnterApp
                ? AppRoutes.onboarding()
                : MainShellView(key: ValueKey(_sessionKey)),
          );
        },
      ),
    );
  }
}
