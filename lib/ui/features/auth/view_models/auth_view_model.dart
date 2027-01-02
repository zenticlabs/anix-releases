import 'dart:async';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/core/config/app_language.dart';
import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

class AuthViewModel extends ChangeNotifier with SafeChangeNotifier {
  AuthViewModel({
    required this._authRepository,
    this.enableDeepLinks = true,
    this.forceAppearanceSetupOnLaunch = AppConfig.forceAppearanceSetupOnLaunch,
  });

  final AuthRepository _authRepository;
  final bool enableDeepLinks;
  final bool forceAppearanceSetupOnLaunch;

  StreamSubscription<Uri>? _linkSub;
  String? _lastHandledToken;
  Future<bool>? _pendingRedirect;
  bool _appearanceSetupDismissedThisLaunch = false;

  static final Uri _redirectUri = Uri.parse(AppConfig.aniListRedirectUri);

  AuthSession _session = const AuthSession(username: '');
  AuthSession get session => _session;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSigningIn = false;

  /// True while a token from the AniList redirect is being exchanged for the
  /// session; the onboarding screen shows a linking state meanwhile.
  bool get isSigningIn => _isSigningIn;

  Object? _error;
  Object? get error => _error;

  /// The account has still to answer the card of its first time in the app
  /// (`WelcomeViewModel`).
  bool get shouldShowAppearanceSetup =>
      _session.isAuthenticated &&
      (forceAppearanceSetupOnLaunch
          ? !_appearanceSetupDismissedThisLaunch
          : !_session.hasCompletedAppearanceSetup);

  /// Whether this version's news are still to be shown, asked once per launch.
  bool takeNews() {
    final hasNews = _hasNews;
    _hasNews = false;
    return hasNews;
  }

  bool _hasNews = false;

  /// Goes up when the app's data must be loaded again (an account setting
  /// changed); the app rebuilds the session's screens for it.
  int get dataRevision => _dataRevision;
  int _dataRevision = 0;

  /// Drops every answer AniList gave and rebuilds the session's screens,
  /// which load again.
  Future<void> reloadAccountData() async {
    await _authRepository.resetAccountData();
    _dataRevision++;
    notifyListeners();
  }

  /// The account's scoring system, read from AniList: every score in the
  /// app is written in it, and it is kept for the next launch.
  void syncScoreFormat(String format) {
    if (!_session.isAuthenticated || format == ScoreScale.format) return;
    ScoreScale.set(format);
    unawaited(_authRepository.saveScoreFormat(format).catchError((_) {}));
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      _session = await _authRepository.loadSession();
      ScoreStyleController.set(_session.scoreStyle);
      final scoreFormat = _session.scoreFormat;
      if (scoreFormat != null) ScoreScale.set(scoreFormat);
      _hasNews = await _authRepository.takeNews(_session);
    } catch (e) {
      _error = e;
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
    // After the first screen: a link that signs in takes a request, which
    // the onboarding shows as such.
    if (enableDeepLinks) await _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      final appLinks = AppLinks();
      final initialUri = await appLinks.getInitialLink();
      if (isDisposed) return;
      if (initialUri != null) {
        await handleOAuthRedirectUri(initialUri);
      }
      if (isDisposed) return;
      await _linkSub?.cancel();
      _linkSub = appLinks.uriLinkStream.listen((uri) {
        unawaited(handleOAuthRedirectUri(uri));
      }, onError: (_) {});
    } catch (_) {
      // Deep links unavailable on unsupported platforms/tests.
    }
  }

  Future<void> launchAniListOAuth() async {
    _error = null;
    notifyListeners();
    try {
      final launched = await launchUrl(
        AppConfig.aniListAuthorizeUri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        _error = const AniListException(AniListErrorCode.authBrowserFailed);
        notifyListeners();
      }
    } catch (_) {
      _error = const AniListException(AniListErrorCode.authBrowserFailed);
      notifyListeners();
    }
  }

  Future<bool> handleOAuthRedirectUri(Uri uri) async {
    if (uri.scheme != _redirectUri.scheme ||
        uri.host != _redirectUri.host ||
        uri.path != _redirectUri.path) {
      return false;
    }

    final pending = _pendingRedirect;
    if (pending != null) {
      return pending;
    }

    final future = _processOAuthRedirect(uri);
    _pendingRedirect = future;
    try {
      return await future;
    } finally {
      if (identical(_pendingRedirect, future)) {
        _pendingRedirect = null;
      }
    }
  }

  Future<bool> _processOAuthRedirect(Uri uri) async {
    if (uri.fragment.isNotEmpty) {
      final Map<String, String> params;
      try {
        params = Uri.splitQueryString(uri.fragment);
      } catch (_) {
        _error = const AniListException(AniListErrorCode.authInvalidResponse);
        notifyListeners();
        return false;
      }
      final token = params['access_token'];
      if (token != null && token.isNotEmpty) {
        if (token == _lastHandledToken) return true;
        final ok = await signInWithToken(token: token);
        if (ok) {
          _lastHandledToken = token;
        }
        return ok;
      }
      final errDesc = params['error_description'] ?? params['error'];
      if (errDesc != null && errDesc.isNotEmpty) {
        _error = AniListException(AniListErrorCode.authDenied, detail: errDesc);
        notifyListeners();
        return false;
      }
    }

    final queryErr =
        uri.queryParameters['error_description'] ??
        uri.queryParameters['error'];
    if (queryErr != null && queryErr.isNotEmpty) {
      _error = AniListException(AniListErrorCode.authDenied, detail: queryErr);
      notifyListeners();
      return false;
    }

    return false;
  }

  Future<bool> signInWithToken({required String token}) async {
    _isLoading = true;
    _isSigningIn = true;
    _error = null;
    notifyListeners();
    try {
      await _authRepository.signInWithToken(token);
      _session = await _authRepository.loadSession();
      ScoreStyleController.set(_session.scoreStyle);
      _appearanceSetupDismissedThisLaunch = false;
      return true;
    } catch (e) {
      _error = e;
      return false;
    } finally {
      _isLoading = false;
      _isSigningIn = false;
      notifyListeners();
    }
  }

  Future<void> enterAsGuest() async {
    _isLoading = true;
    _error = null;
    _lastHandledToken = null;
    notifyListeners();
    try {
      await _authRepository.enterAsGuest();
      _session = await _authRepository.loadSession();
      ScoreStyleController.set(_session.scoreStyle);
      _appearanceSetupDismissedThisLaunch = false;
    } catch (e) {
      _error = e;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setUseDynamicCoverTheme(bool value) async {
    _session = _session.copyWith(useDynamicCoverTheme: value);
    notifyListeners();
    try {
      await _authRepository.saveUseDynamicCoverTheme(value);
    } catch (_) {}
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (language == _session.language) return;
    _session = _session.copyWith(language: language);
    notifyListeners();
    try {
      await _authRepository.saveLanguage(language);
    } catch (_) {}
  }

  /// Picks up a language changed outside the app (Android's app settings).
  Future<void> syncLanguage() async {
    if (!_isInitialized) return;
    try {
      final language = await _authRepository.loadLanguage();
      if (language == _session.language) return;
      _session = _session.copyWith(language: language);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setScoreStyle(AppScoreStyle style) async {
    _session = _session.copyWith(scoreStyle: style);
    ScoreStyleController.set(style);
    notifyListeners();
    try {
      await _authRepository.saveScoreStyle(style);
    } catch (_) {}
  }

  Future<void> setNavStyle(AppNavStyle style) async {
    _session = _session.copyWith(navStyle: style);
    notifyListeners();
    try {
      await _authRepository.saveNavStyle(style);
    } catch (_) {}
  }

  Future<void> setLastTabIndex(int index) async {
    _session = _session.copyWith(lastTabIndex: index);
    try {
      await _authRepository.saveLastTabIndex(index);
    } catch (_) {}
  }

  Future<void> completeAppearanceSetup() async {
    _appearanceSetupDismissedThisLaunch = true;
    _session = _session.copyWith(hasCompletedAppearanceSetup: true);
    notifyListeners();
    try {
      await _authRepository.saveAppearanceSetupCompleted(true);
    } catch (_) {}
  }

  Future<void> signOut() async {
    _lastHandledToken = null;
    _error = null;
    await _authRepository.signOut();
    _session = await _authRepository.loadSession();
    ScoreStyleController.set(_session.scoreStyle);
    ScoreScale.set('POINT_10_DECIMAL');
    notifyListeners();
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  Future<bool> postingTermsAccepted() => _authRepository.postingTermsAccepted();

  Future<void> acceptPostingTerms() => _authRepository.acceptPostingTerms();
}
