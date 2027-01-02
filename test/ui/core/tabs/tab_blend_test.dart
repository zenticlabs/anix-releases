import 'package:anix/app.dart';
import 'package:anix/core/config/app_config.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/tabs/tab_blend.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_auth.dart';
import '../../../helpers/fake_media_repository.dart';
import '../../../helpers/fake_notification_repository.dart';
import '../../../helpers/fake_user_repository.dart';
import '../../../helpers/nav_bar.dart';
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
        'anix_list_layout_picked': true,
        'anix_seen_news': AppConfig.news,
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
      for (final index in [1, 2, 3, 2, 0]) {
        await tester.tap(navTab(index));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 45));
        }
        expect(tester.takeException(), isNull);
      }
      // Explore's titles take turns by themselves.
      await tester.tap(navTab(1));
      await tester.pump(const Duration(seconds: 7));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.tap(navTab(0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byTooltip('Search anime...').hitTestable());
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

  const colors = [Colors.red, Colors.green, Colors.blue, Colors.white];

  /// Four plain pages, [index] the open one.
  Widget tabs(int index, {bool still = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: TabBlend(
        index: index,
        children: [
          for (var i = 0; i < 4; i++)
            ColoredBox(
              key: ValueKey('page $i'),
              color: colors[i],
              child: Semantics(
                label: 'page $i',
                child: const SizedBox.expand(),
              ),
            ),
        ],
      ),
    ),
  );

  /// The color on the screen, as a phone would show it.
  Future<Color> color(WidgetTester tester) async {
    final drawn = tester.renderObject<RenderRepaintBoundary>(
      find
          .descendant(
            of: find.byType(TabBlend),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    final bytes = await tester.runAsync(() async {
      final image = await drawn.toImage(pixelRatio: 0.1);
      final data = await image.toByteData();
      image.dispose();
      return data!.buffer.asUint8List();
    });
    final at = (bytes!.length ~/ 8) * 4;
    return Color.fromARGB(255, bytes[at], bytes[at + 1], bytes[at + 2]);
  }

  /// The pages whose tickers run.
  List<int> awake(WidgetTester tester) => [
    for (var i = 0; i < 4; i++)
      if (TickerMode.valuesOf(
        tester.element(find.byKey(ValueKey('page $i'), skipOffstage: false)),
      ).enabled)
        i,
  ];

  void expectOnly(WidgetTester tester, int page) {
    for (var i = 0; i < 4; i++) {
      final found = find.byKey(ValueKey('page $i'));
      expect(found, i == page ? findsOneWidget : findsNothing);
    }
    expect(awake(tester), [page]);
  }

  testWidgets('a tab melts over the old one, and nothing moves', (
    tester,
  ) async {
    for (final (from, to) in [(0, 1), (1, 0), (0, 3), (3, 2)]) {
      await tester.pumpWidget(tabs(from));
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.tabAtRest);
      expect(await color(tester), isSameColorAs(colors[from]));
      await tester.pumpWidget(tabs(to));
      // Half of each in the first frame, then ever more of the new one.
      Color mix(double left) => Color.lerp(colors[to], colors[from], left)!;
      expect(await color(tester), isSameColorAs(mix(0.5), threshold: 0.02));
      await tester.pump(AppMotion.tab * 0.5);
      final left = 0.5 * (1 - Curves.easeOut.transform(0.5));
      expect(await color(tester), isSameColorAs(mix(left), threshold: 0.02));
      expect(tester.getTopLeft(find.byKey(ValueKey('page $to'))), Offset.zero);
      await tester.pump(AppMotion.tab);
      expect(await color(tester), isSameColorAs(colors[to]));
      await tester.pump(AppMotion.tabAtRest);
      expectOnly(tester, to);
    }
  });

  testWidgets('pages wake and sleep only once all is at rest', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(tabs(0));
    await tester.pumpWidget(tabs(2));
    await tester.pump(AppMotion.tabAtRest - const Duration(milliseconds: 20));
    expect(awake(tester), [0]);
    expect(find.bySemanticsLabel('page 2'), findsNothing);
    await tester.pump(const Duration(milliseconds: 40));
    expect(awake(tester), [2]);
    expect(find.bySemanticsLabel('page 2'), findsOneWidget);
    expect(find.bySemanticsLabel('page 0'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a tap halfway leaves only the tab it asks for', (tester) async {
    for (final next in [0, 1, 3]) {
      await tester.pumpWidget(tabs(0));
      await tester.pump(AppMotion.tabAtRest);
      await tester.pumpWidget(tabs(2));
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pumpWidget(tabs(next));
      await tester.pumpAndSettle();
      await tester.pump(AppMotion.tabAtRest);
      expectOnly(tester, next);
      expect(await color(tester), isSameColorAs(colors[next]));
    }
  });

  testWidgets('only the open tab takes taps', (tester) async {
    await tester.pumpWidget(tabs(3));
    await tester.pumpWidget(tabs(1));
    await tester.pump();
    expect(find.byKey(const ValueKey('page 1')).hitTestable(), findsOneWidget);
    expect(
      find.byKey(const ValueKey('page 3'), skipOffstage: false).hitTestable(),
      findsNothing,
    );
    await tester.pump(AppMotion.tabAtRest);
  });

  testWidgets('with reduced motion it changes at once', (tester) async {
    await tester.pumpWidget(tabs(0, still: true));
    await tester.pumpWidget(tabs(3, still: true));
    expectOnly(tester, 3);
    expect(tester.hasRunningAnimations, isFalse);
    // Asked for in the middle of a change, too.
    await tester.pumpWidget(tabs(1));
    await tester.pump(const Duration(milliseconds: 30));
    await tester.pumpWidget(tabs(2, still: true));
    await tester.pump();
    expectOnly(tester, 2);
    expect(await color(tester), isSameColorAs(colors[2]));
  });
}
