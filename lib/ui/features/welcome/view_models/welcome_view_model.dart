import 'dart:async';

import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/data/repositories/phone_notification_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/utils/safe_change_notifier.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/phone_notifications_view_model.dart';
import 'package:flutter/foundation.dart';

/// What Suri's card asks, one thing at a time.
enum WelcomeStep { list, greeting, navBar, alerts }

/// What the phone may tell of, as the card offers it.
enum WelcomeAlert {
  episodes([]),
  seasons(['RELATED_MEDIA_ADDITION']),
  social(['ACTIVITY_REPLY', 'ACTIVITY_LIKE', 'ACTIVITY_REPLY_LIKE']);

  const WelcomeAlert(this.options);

  /// AniList's own names of it; the episodes have a switch apart.
  final List<String> options;
}

/// The first time of an account in the app: a card over its real pages, each
/// answer at work at once. It waits for the lists, which say which one it is:
/// with titles, how to see them, the bar and the alerts; without any, over
/// Explore, a welcome and the bar.
class WelcomeViewModel extends ChangeNotifier with SafeChangeNotifier {
  WelcomeViewModel({
    required this._authViewModel,
    required this._myListViewModel,
    required this._notificationsViewModel,
    required this._phoneNotificationsViewModel,
  }) {
    _myListViewModel.addListener(_onListChanged);
    _onListChanged();
  }

  final AuthViewModel _authViewModel;
  final MyListViewModel _myListViewModel;
  final NotificationsViewModel _notificationsViewModel;
  final PhoneNotificationsViewModel _phoneNotificationsViewModel;

  static const _ofList = [
    WelcomeStep.list,
    WelcomeStep.navBar,
    WelcomeStep.alerts,
  ];
  static const _ofNewAccount = [WelcomeStep.greeting, WelcomeStep.navBar];

  List<WelcomeStep> _steps = const [];
  int _index = 0;

  /// From signing in until the last answer, the wait for the lists included.
  bool get isPending => _authViewModel.shouldShowAppearanceSetup;

  /// What the card asks now; null without one.
  WelcomeStep? get step => isPending ? _steps.elementAtOrNull(_index) : null;
  int get stepCount => _steps.length;
  int get stepIndex => _index;
  bool get isFirst => _index == 0;

  /// The covers are about to come into the List for the first time.
  bool get bringsList => isPending && _index == 0;

  /// A list with nothing in it has nothing to show: the card is over Explore.
  bool get isNewAccount => _steps.firstOrNull == WelcomeStep.greeting;

  String get userName => _authViewModel.session.username;

  int get titleCount => MediaType.values.fold(
    0,
    (sum, type) => sum + _myListViewModel.entriesFor(type).length,
  );

  void _onListChanged() {
    if (!isPending || !MediaType.values.every(_myListViewModel.hasLoadedType)) {
      return;
    }
    // Imported meanwhile, the titles deserve the questions of a list.
    final isEmpty = titleCount == 0;
    if (_steps.isNotEmpty && (isEmpty || step != WelcomeStep.greeting)) {
      return;
    }
    _steps = isEmpty ? _ofNewAccount : _ofList;
    _index = 0;
    notifyListeners();
  }

  ListViewMode get layout => _myListViewModel.viewMode;

  /// The layout picked here, for the page to melt into it.
  ListViewMode? get pickedLayout => _pickedLayout;
  ListViewMode? _pickedLayout;

  void pickLayout(ListViewMode mode) {
    if (mode == layout) return;
    // Before the List changes, which draws the page again.
    _pickedLayout = mode;
    _myListViewModel.setViewMode(mode);
    notifyListeners();
  }

  AppNavStyle get navStyle => _authViewModel.session.navStyle;

  void pickNavStyle(AppNavStyle style) {
    if (style == navStyle) return;
    unawaited(_authViewModel.setNavStyle(style));
    notifyListeners();
  }

  final Map<WelcomeAlert, bool> _pickedAlerts = {};

  /// As it is in the account, unless changed here. AniList has all of them on
  /// at first.
  bool isOn(WelcomeAlert alert) => _pickedAlerts[alert] ?? _isOnNow(alert);

  bool _isOnNow(WelcomeAlert alert) =>
      switch (_notificationsViewModel.preferences) {
        null => true,
        final now when alert == WelcomeAlert.episodes =>
          now.airingNotifications,
        final now => alert.options.any(now.isEnabled),
      };

  bool get wantsAlerts => WelcomeAlert.values.any(isOn);

  /// The alert shown as an example: the last one turned on. It counts the
  /// times, as the same one may come again.
  ({WelcomeAlert alert, int times})? get example => _example;
  ({WelcomeAlert alert, int times})? _example;
  int _examples = 0;

  void _show(WelcomeAlert alert) =>
      _example = (alert: alert, times: ++_examples);

  void toggleAlert(WelcomeAlert alert) {
    final isOn = !this.isOn(alert);
    _pickedAlerts[alert] = isOn;
    if (isOn) {
      _show(alert);
    } else if (_example?.alert == alert) {
      _example = null;
    }
    notifyListeners();
  }

  /// An anime of the user's for the example, better one still coming out.
  ({String title, int episode})? get exampleEpisode {
    final entries = _myListViewModel.entriesFor(MediaType.anime);
    final watching = entries.where((e) => e.status == MediaListStatus.current);
    final entry =
        watching.where((e) => e.media.isReleasing).firstOrNull ??
        watching.firstOrNull ??
        entries.firstOrNull;
    if (entry == null) return null;
    final next = entry.media.nextAiringEpisode?.episode ?? 0;
    return (
      title: entry.media.title.userPreferred,
      episode: next > 1 ? next - 1 : entry.progress + 1,
    );
  }

  void next() {
    if (step == null) return;
    if (_index == _steps.length - 1) return finish();
    _index++;
    switch (step) {
      // For its switches to be right when the next step comes.
      case WelcomeStep.navBar when !isNewAccount:
        unawaited(_loadPreferences());
      case WelcomeStep.alerts:
        final on = WelcomeAlert.values.where(isOn).firstOrNull;
        if (on != null) _show(on);
      default:
    }
    notifyListeners();
  }

  void back() {
    if (step == null || isFirst) return;
    _index--;
    _example = null;
    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    await _notificationsViewModel.loadPreferences();
    notifyListeners();
  }

  /// Closes the card. [answer] is what it said of the alerts.
  void finish([
    PhoneNotificationsAnswer answer = PhoneNotificationsAnswer.notAsked,
  ]) {
    if (!isPending) return;
    _example = null;
    unawaited(_phoneNotificationsViewModel.start(answer: answer));
    unawaited(_authViewModel.completeAppearanceSetup());
    notifyListeners();
  }

  void declineAlerts() => finish(PhoneNotificationsAnswer.no);

  /// Android asks next. What was changed is kept in the account, which may
  /// fail: the card is gone by then.
  Future<void> acceptAlerts() async {
    if (!wantsAlerts) return declineAlerts();
    final picked = Map.of(_pickedAlerts);
    finish(PhoneNotificationsAnswer.yes);
    if (picked.isEmpty) return;
    final inbox = _notificationsViewModel;
    await inbox.loadPreferences();
    if (inbox.preferences == null) {
      Error.throwWithStackTrace(
        inbox.preferencesError ??
            const AniListException(AniListErrorCode.requestFailed),
        StackTrace.current,
      );
    }
    picked.removeWhere((alert, isOn) => _isOnNow(alert) == isOn);
    await inbox.updatePreferences(
      airing: picked[WelcomeAlert.episodes],
      options: {
        for (final MapEntry(key: alert, value: isOn) in picked.entries)
          for (final option in alert.options) option: isOn,
      },
    );
  }

  @override
  void dispose() {
    _myListViewModel.removeListener(_onListChanged);
    super.dispose();
  }
}
