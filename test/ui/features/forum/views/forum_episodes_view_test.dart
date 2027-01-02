import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/features/forum/view_models/forum_threads_view_model.dart';
import 'package:anix/ui/features/forum/views/forum_episodes_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_forum_repository.dart';

void main() {
  testWidgets('shows every discussion as a cover, with large text too', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final media = Media.fromJson(const {'id': 7, 'type': 'MANGA'});
    final viewModel = ForumThreadsViewModel(
      repository: FakeForumRepository()
        ..threads = [
          for (var id = 1; id < 8; id++) releaseThread(id, media: media),
        ],
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: ForumEpisodesView(viewModel: viewModel),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Work 1'), findsOneWidget);
    expect(find.text('Ch. 3'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
