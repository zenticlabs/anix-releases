import 'dart:async';

import 'package:anix/data/repositories/search_history_repository.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/pump.dart';

class _HeldSchedule extends RaceFakeMediaRepository {
  final answer = Completer<List<AiringScheduleItem>>();

  @override
  Future<List<AiringScheduleItem>> getWeeklyAiringSchedule({
    bool forceRefresh = false,
  }) => answer.future;
}

void main() {
  testWidgets('opens loading, over a page that listens to the same data', (
    tester,
  ) async {
    final media = _HeldSchedule();
    final auth = AuthViewModel(authRepository: FakeAuthRepository());
    final myList = MyListViewModel(mediaRepository: media, authViewModel: auth);
    final discover = DiscoverViewModel(
      mediaRepository: media,
      searchHistoryRepository: SearchHistoryRepository(
        storage: AuthStorageService(),
      ),
    );
    addTearDown(() {
      discover.dispose();
      myList.dispose();
      auth.dispose();
    });
    await tester.pumpWidget(
      withProviders(
        authViewModel: auth,
        myListViewModel: myList,
        discoverViewModel: discover,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: ListenableBuilder(
            listenable: discover,
            builder: (context, _) => TextButton(
              onPressed: () => AppRoutes.airingCalendar(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // Its first frame is laid out before it is on stage.
    expect(find.byType(RowListSkeleton, skipOffstage: false), findsOneWidget);

    media.answer.complete(const []);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RowListSkeleton), findsNothing);
    expect(find.text('Refresh'), findsOneWidget);
  });
}
