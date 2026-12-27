import 'package:anix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_anix_forum.dart';
import 'pump.dart';

/// Opens a screen of AniX's forum in Portuguese, with text 1.6× as large.
Future<void> openForumScreen(
  WidgetTester tester,
  ForumWorld world,
  Future<void> Function(BuildContext context) open,
) async {
  tester.view.physicalSize = const Size(360, 1500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    withProviders(
      authViewModel: world.auth,
      profileViewModel: world.profile,
      aniXForumRepository: world.repository,
      aniXForumViewModel: world.viewModel,
      child: MaterialApp(
        locale: const Locale('pt'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => open(context),
            child: const Text('abrir'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await settleForum(tester);
}

Future<void> settleForum(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(tester.takeException(), isNull);
}

Future<void> tapIt(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await settleForum(tester);
}
