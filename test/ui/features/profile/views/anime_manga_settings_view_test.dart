import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/account_options.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_switch.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/profile/view_models/account_options_view_model.dart';
import 'package:anix/ui/features/profile/views/anime_manga_settings_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_account_options_repository.dart';
import '../../../../helpers/fake_auth.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('picks titles and adult content at 1.6x text', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = MemoryAccountOptionsRepository(
      const AccountOptions(titleLanguage: 'ROMAJI_STYLISED'),
    );
    final vm = (await tester.runAsync(() async {
      final auth = AuthViewModel(authRepository: SignedInAuthRepository());
      await auth.initialize();
      return AccountOptionsViewModel(repository: repo, authViewModel: auth);
    }))!;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(1.6),
          ),
          child: AnimeMangaSettingsView(viewModel: vm),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // A stylised language reads as its base one.
    expect(find.text('Romaji'), findsOneWidget);

    // Picking the language it already has saves nothing.
    await tester.tap(find.text('Title language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Romaji (Shingeki no Kyojin)'));
    await tester.pumpAndSettle();
    expect(repo.saves, 0);

    await tester.tap(find.text('Title language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English (Attack on Titan)'));
    await tester.pumpAndSettle();
    expect(repo.stored.titleLanguage, 'ENGLISH');
    expect(find.text('English'), findsOneWidget);

    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(repo.stored.displayAdultContent, isTrue);
    expect(vm.takeNeedsReload(), isTrue);
  });
}
