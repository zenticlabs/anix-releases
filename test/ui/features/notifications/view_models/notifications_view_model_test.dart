import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/notification_models.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/notifications/view_models/notifications_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_notification_repository.dart';

void main() {
  test(
    'NotificationsViewModel highlights unread items, filters categories, and rolls back failed preference saves',
    () async {
      final authVm = AuthViewModel(
        authRepository: SignedInAuthRepository(),
        enableDeepLinks: false,
      );
      await authVm.initialize();
      final notificationRepo = FakeNotificationRepository();
      final vm = NotificationsViewModel(
        notificationRepository: notificationRepo,
        authViewModel: authVm,
      );

      await vm.refreshUnreadCount(force: true);
      expect(vm.unreadCount, 2);

      await vm.loadNotifications(force: true, markAsRead: true);
      expect(vm.unreadCount, 0);
      expect(vm.items.length, 3);
      expect(vm.items[0].isUnread, isTrue);
      expect(vm.items[1].isUnread, isTrue);
      expect(vm.items[2].isUnread, isFalse);

      await vm.setCategory(AniListNotificationCategory.airing);
      expect(notificationRepo.requestedTypeFilters.last, ['AIRING']);
      expect(vm.items.length, 1);
      expect(vm.items.first.type, 'AIRING');

      await vm.loadPreferences();
      expect(vm.preferences?.isEnabled('ACTIVITY_REPLY'), isTrue);
      await vm.toggleNotificationOptions({'ACTIVITY_REPLY': false});
      expect(vm.preferences?.isEnabled('ACTIVITY_REPLY'), isFalse);

      notificationRepo.throwOnUpdatePreferences = true;
      await expectLater(
        () => vm.toggleNotificationOptions({'ACTIVITY_REPLY': true}),
        throwsA(isA<AniListException>()),
      );
      expect(vm.preferences?.isEnabled('ACTIVITY_REPLY'), isFalse);

      vm.dispose();
      authVm.dispose();
    },
  );

  test('going back to all of them marks them as read', () async {
    final authVm = AuthViewModel(
      authRepository: SignedInAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(authVm.dispose);
    await authVm.initialize();
    final repository = FakeNotificationRepository();
    final vm = NotificationsViewModel(
      notificationRepository: repository,
      authViewModel: authVm,
    );
    addTearDown(vm.dispose);
    await vm.refreshUnreadCount();
    await vm.setCategory(AniListNotificationCategory.airing);
    expect(vm.unreadCount, 2);

    await vm.setCategory(AniListNotificationCategory.all);
    expect((vm.unreadCount, repository.unread), (0, 0));
    expect(vm.items.map((n) => n.isUnread), [true, true, false]);
  });
}
