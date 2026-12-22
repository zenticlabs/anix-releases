import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_year_recap_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/fake_auth.dart';
import '../../../../../helpers/fake_media_repository.dart';
import '../../../../../helpers/year_samples.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('is there only in season, with something finished', (
    tester,
  ) async {
    final repository = FakeMediaRepository()
      ..userListBuilder = (_, type) => [finished(1, type: type)];
    final auth = AuthViewModel(
      authRepository: FakeAuthRepository()..lastSignedToken = 'token',
      enableDeepLinks: false,
    );
    await auth.initialize();
    final lists = MyListViewModel(
      mediaRepository: repository,
      authViewModel: auth,
    );
    addTearDown(lists.dispose);
    addTearDown(auth.dispose);

    Future<void> pumpAt(DateTime now) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.6,
          child: Scaffold(
            body: ProfileYearRecapRow(
              profile: const UserProfile(id: 1, name: 'bia'),
              myListViewModel: lists,
              now: now,
            ),
          ),
        ),
      ),
    );

    const title = 'Your 2026 in pictures';
    await pumpAt(DateTime(2026, 12, 21));
    expect(find.text(title), findsNothing);

    await lists.loadLists(both: true);
    await pumpAt(DateTime(2027, 1, 5));
    expect(find.text(title), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAt(DateTime(2026, 11, 30));
    expect(find.text(title), findsNothing);
  });
}
