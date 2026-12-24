import 'dart:math' as math;

import 'package:anix/app.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/tabs/tab_pose.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_auth.dart';
import '../../../helpers/fake_media_repository.dart';
import '../../../helpers/fake_notification_repository.dart';
import '../../../helpers/fake_user_repository.dart';
import '../../../helpers/sample_entries.dart';

void main() {
  for (final scale in [1.0, 1.6]) {
    testWidgets('goes round the tabs at $scale', (tester) async {
      tester.view.physicalSize = const Size(384, 830);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 34);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({
        'anilist_username': 'animefan',
        'anilist_user_id': 1,
        'anix_appearance_setup_completed': true,
      });
      final graphql = AniListGraphqlService();
      addTearDown(graphql.close);
      final media = StaticListMediaRepository(graphql, [
        for (var i = 1; i < 9; i++) sampleEntry(id: i),
        for (var i = 20; i < 23; i++)
          sampleEntry(id: i, status: MediaListStatus.completed),
      ]);
      await tester.pumpWidget(
        AniXApp(
          authRepositoryOverride: AuthRepository(
            graphqlService: graphql,
            storageService: AuthStorageService(
              secureStorage: MemorySecureStorage('fake_token'),
            ),
          ),
          mediaRepositoryOverride: media,
          userRepositoryOverride: StubProfileUserRepository(graphql, media),
          notificationRepositoryOverride: FakeNotificationRepository(unread: 0),
          forceAppearanceSetupOnLaunch: false,
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      final tabs = find.byType(NavigationDestination);
      for (final index in [1, 2, 3, 2, 0]) {
        await tester.tap(tabs.at(index));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 45));
        }
        expect(tester.takeException(), isNull);
      }
      // Explore's titles take turns by themselves.
      await tester.tap(tabs.at(1));
      await tester.pump(const Duration(seconds: 7));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.tap(tabs.at(0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField).hitTestable(), 'Frieren');
      await tester.pump(const Duration(seconds: 1));
      // Typing keeps the field, though what is above it goes away.
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).hitTestable())
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.enterText(
        find.byType(TextField).hitTestable(),
        'nothing here',
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField).hitTestable(), '');
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.dragFrom(const Offset(190, 600), const Offset(0, -500));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }

  test('every piece ends in its place, with nothing left of the old page', () {
    const end = 300.0;
    expect(tabMoveDuration.inMilliseconds, end);
    expect(tabBlendAt(end), 1);
    for (final hasOldPicture in [true, false]) {
      for (final kind in TabPartKind.values) {
        expect(
          tabPose(kind, TabRole.entering, end, hasOldPicture: hasOldPicture),
          (dx: 0.0, opacity: 1.0, reveal: 1.0),
          reason: '$kind',
        );
      }
    }
  });

  test('the new picture uncovers over the old one, both still', () {
    for (var now = 0.0; now <= 300; now += 10) {
      final entering = tabPose(TabPartKind.picture, TabRole.entering, now);
      final leaving = tabPose(TabPartKind.picture, TabRole.leaving, now);
      expect((entering.dx, leaving.dx), (0.0, 0.0));
      // The old one is whole where the new one is not there yet.
      if (entering.reveal < 0.99) expect(leaving.opacity, 1, reason: '$now');
    }
    // The old list waits for the new page to cover it.
    expect(tabPose(TabPartKind.rest, TabRole.leaving, 99).opacity, 1);
    expect(tabBlendAt(100), 1);
  });

  test('without pieces on both sides the old page stays whole', () {
    for (final kind in TabPartKind.values) {
      expect(tabPose(kind, TabRole.leaving, 90, hasOldPicture: false), (
        dx: 0.0,
        opacity: 1.0,
        reveal: 1.0,
      ));
    }
  });

  test('a piece comes from its side and goes only a little past its place', () {
    for (final side in [1.0, -1.0]) {
      final offsets = [
        for (var now = 0.0; now <= 300; now += 4)
          side *
              tabPose(TabPartKind.cover, TabRole.entering, now, side: side).dx,
      ];
      expect(offsets.first, 64);
      expect(offsets.reduce(math.min), inExclusiveRange(-8, -1));
    }
  });
}
