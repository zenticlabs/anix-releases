import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/domain/utils/media_list_query.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/sample_entries.dart';
import '../../../../helpers/welcome.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<WelcomeParts> withTitles() => welcomeParts([sampleEntry(id: 1)]);

  test('it waits for the lists to know what to ask', () async {
    final parts = await withTitles();
    expect(parts.welcome.isPending, isTrue);
    expect(parts.welcome.step, isNull);

    await parts.list.loadLists(both: true);
    expect(parts.welcome.step, WelcomeStep.list);
    expect(parts.welcome.stepCount, 3);
    expect(parts.welcome.titleCount, 1);
  });

  test('lists that did not come ask nothing yet', () async {
    final parts = await withTitles();
    parts.media.userListBuilder = (_, _) =>
        throw const AniListException(AniListErrorCode.offline);
    await parts.list.loadLists(both: true);
    expect(parts.welcome.step, isNull);
    expect(parts.phone.permissionRequests, 0);
  });

  test('each answer is at work at once', () async {
    final parts = await withTitles();
    await parts.list.loadLists(both: true);
    parts.welcome.pickLayout(ListViewMode.grid);
    expect(parts.list.viewMode, ListViewMode.grid);
    expect(parts.welcome.pickedLayout, ListViewMode.grid);
    parts.welcome.next();
    parts.welcome.pickNavStyle(AppNavStyle.fixed);
    expect(parts.auth.session.navStyle, AppNavStyle.fixed);
    parts.welcome.back();
    expect(parts.welcome.step, WelcomeStep.list);
    expect(parts.auth.session.hasCompletedAppearanceSetup, isFalse);
  });

  test('a new account is not asked about the list nor the alerts', () async {
    final parts = await welcomeParts(const []);
    await parts.list.loadLists(both: true);
    expect(parts.welcome.step, WelcomeStep.greeting);
    expect(parts.welcome.isNewAccount, isTrue);
    parts.welcome.next();
    expect(parts.welcome.step, WelcomeStep.navBar);
    parts.welcome.next();
    await pumpEventQueue();
    expect(parts.welcome.step, isNull);
    expect(parts.auth.session.hasCompletedAppearanceSetup, isTrue);
    expect(parts.phone.permissionRequests, 0);
  });

  test('with a list imported meanwhile, it starts over about it', () async {
    final parts = await welcomeParts(const []);
    await parts.list.loadLists(both: true);
    parts.media.userListBuilder = (_, type) =>
        type == MediaType.anime ? [sampleEntry(id: 1)] : const [];
    await parts.list.loadLists(both: true, forceRefresh: true);
    expect(parts.welcome.step, WelcomeStep.list);
    expect(parts.welcome.isNewAccount, isFalse);
  });

  group('the alerts', () {
    Future<WelcomeParts> atAlerts({bool likes = true}) async {
      final parts = await withTitles();
      parts.inbox.prefs = NotificationPreferences(
        airingNotifications: true,
        options: {
          'RELATED_MEDIA_ADDITION': false,
          'ACTIVITY_REPLY': likes,
          'ACTIVITY_LIKE': likes,
          'ACTIVITY_REPLY_LIKE': likes,
          'FOLLOWING': false,
        },
      );
      await parts.list.loadLists(both: true);
      parts.welcome
        ..next()
        ..next();
      await pumpEventQueue();
      expect(parts.welcome.step, WelcomeStep.alerts);
      return parts;
    }

    test('start as they are in the account', () async {
      final parts = await atAlerts();
      expect(parts.welcome.isOn(WelcomeAlert.episodes), isTrue);
      expect(parts.welcome.isOn(WelcomeAlert.seasons), isFalse);
      expect(parts.welcome.isOn(WelcomeAlert.social), isTrue);
    });

    test('a yes asks Android and saves only what was changed', () async {
      final parts = await atAlerts();
      parts.welcome
        ..toggleAlert(WelcomeAlert.seasons)
        ..toggleAlert(WelcomeAlert.social);
      await parts.welcome.acceptAlerts();
      await pumpEventQueue();
      expect(parts.phone.permissionRequests, 1);
      expect(parts.phone.enabled, isTrue);
      expect(parts.inbox.prefs.airingNotifications, isTrue);
      expect(parts.inbox.prefs.options, {
        'RELATED_MEDIA_ADDITION': true,
        'ACTIVITY_REPLY': false,
        'ACTIVITY_LIKE': false,
        'ACTIVITY_REPLY_LIKE': false,
        'FOLLOWING': false,
      });
    });

    test('a no changes nothing in the account and asks nothing', () async {
      final parts = await atAlerts();
      parts.welcome
        ..toggleAlert(WelcomeAlert.episodes)
        ..declineAlerts();
      await pumpEventQueue();
      expect(parts.phone.permissionRequests, 0);
      expect(parts.phone.enabled, isFalse);
      expect(parts.inbox.prefs.airingNotifications, isTrue);
      expect(parts.auth.session.hasCompletedAppearanceSetup, isTrue);
    });

    test('with all of them off, a yes is a no', () async {
      final parts = await atAlerts(likes: false);
      parts.welcome.toggleAlert(WelcomeAlert.episodes);
      expect(parts.welcome.wantsAlerts, isFalse);
      await parts.welcome.acceptAlerts();
      await pumpEventQueue();
      expect(parts.phone.permissionRequests, 0);
      expect(parts.inbox.prefs.airingNotifications, isTrue);
    });

    test('a change AniList refuses is told', () async {
      final parts = await atAlerts();
      parts.inbox.throwOnUpdatePreferences = true;
      parts.welcome.toggleAlert(WelcomeAlert.seasons);
      await expectLater(
        parts.welcome.acceptAlerts(),
        throwsA(isA<AniListException>()),
      );
      expect(parts.auth.session.hasCompletedAppearanceSetup, isTrue);
    });

    test('the example follows the last one turned on', () async {
      final parts = await atAlerts();
      final vm = parts.welcome;
      expect(vm.example?.alert, WelcomeAlert.episodes);
      vm.toggleAlert(WelcomeAlert.seasons);
      expect(vm.example?.alert, WelcomeAlert.seasons);
      vm.toggleAlert(WelcomeAlert.social);
      expect(vm.example?.alert, WelcomeAlert.seasons);
      vm.toggleAlert(WelcomeAlert.seasons);
      expect(vm.example, isNull);
    });
  });

  test('the example is about an anime still coming out', () async {
    final parts = await welcomeParts([
      sampleEntry(id: 1),
      MediaListEntry(
        id: 2,
        mediaId: 2,
        status: MediaListStatus.current,
        score: 0,
        progress: 3,
        media: const Media(
          id: 2,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'ONE PIECE'),
          status: 'RELEASING',
          nextAiringEpisode: AiringEpisode(episode: 1186, airingAt: 1),
        ),
      ),
    ]);
    await parts.list.loadLists(both: true);
    expect(parts.welcome.exampleEpisode, (title: 'ONE PIECE', episode: 1185));
  });
}
