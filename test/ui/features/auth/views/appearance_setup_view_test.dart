import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/data/repositories/auth_repository.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/data/services/auth_storage_service.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/views/appearance_setup_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';

void main() {
  tearDown(() {
    ScoreStyleController.set(AppScoreStyle.minimal);
  });

  testWidgets(
    'AppearanceSetupView renders and interacts cleanly at 1.6x TextScaler',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({});
      final graphql = AniListGraphqlService();
      addTearDown(graphql.close);

      final authRepo = AuthRepository(
        graphqlService: graphql,
        storageService: AuthStorageService(
          secureStorage: MemorySecureStorage('fake_token'),
        ),
      );
      final authVm = AuthViewModel(
        authRepository: authRepo,
        enableDeepLinks: false,
      );
      addTearDown(authVm.dispose);
      await authVm.initialize();

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: MaterialApp(
            theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
            home: AppearanceSetupView(authViewModel: authVm),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Red'));
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('Rank'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      await tester.tap(find.text('Rank'));
      await tester.pump();

      expect(authVm.session.accentPreset, AppAccentPreset.crimsonCinema);
      expect(authVm.session.scoreStyle, AppScoreStyle.rank);
      expect(tester.takeException(), isNull);
    },
  );
}
