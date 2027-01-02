import 'dart:async';

import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/l10n/app_localizations.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/onboarding_view.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_slide_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_launcher.dart';
import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/trending_media_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('OnboardingView renders AniX 1-tap OAuth and guest button', (
    WidgetTester tester,
  ) async {
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: OnboardingView(
          viewModel: OnboardingViewModel(
            mediaRepository: FakeMediaRepository(),
          ),
          authViewModel: authVm,
        ),
      ),
    );

    expect(find.text('AniX'), findsOneWidget);
    expect(find.text('Continue with AniList'), findsOneWidget);
    expect(find.text('Look around first'), findsOneWidget);

    await tester.tap(find.text('Look around first'));
    await tester.pump();

    expect(authVm.session.isGuest, isTrue);
    expect(authVm.session.canEnterApp, isTrue);
  });

  testWidgets('shows the linking state while the sign-in runs', (
    WidgetTester tester,
  ) async {
    final repo = _SlowSignInRepository();
    final authVm = AuthViewModel(authRepository: repo, enableDeepLinks: false);
    await authVm.initialize();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: OnboardingView(
          viewModel: OnboardingViewModel(
            mediaRepository: FakeMediaRepository(),
          ),
          authViewModel: authVm,
        ),
      ),
    );
    expect(find.text('Linking your account'), findsNothing);

    final signIn = authVm.signInWithToken(token: 'token');
    await tester.pump();
    expect(find.text('Linking your account'), findsOneWidget);

    repo.release.complete();
    await signIn;
    await tester.pump();
    expect(find.text('Linking your account'), findsNothing);
  });

  Future<void> pumpSlides(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
    bool reducedMotion = false,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final authVm = AuthViewModel(
      authRepository: FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(authVm.dispose);
    await authVm.initialize();
    final vm = OnboardingViewModel(
      mediaRepository: TrendingMediaRepository(),
      readCoverTop: calmCoverTop,
    );
    addTearDown(vm.dispose);
    await vm.loadTitles();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducedMotion,
          ),
          child: child!,
        ),
        home: OnboardingView(viewModel: vm, authViewModel: authVm),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  OnboardingSlideCard card(WidgetTester tester) =>
      tester.widget(find.byType(OnboardingSlideCard));

  testWidgets('a topic shows its slide, and tapped again its next title', (
    tester,
  ) async {
    await pumpSlides(tester, reducedMotion: true);
    expect(card(tester).topic, OnboardingTopic.track);

    await tester.tap(find.text('New episodes'));
    await tester.pumpAndSettle();
    expect(find.text('Episode 11 is out'), findsOneWidget);
    final first = card(tester).media.id;

    await tester.tap(find.text('New episodes'));
    await tester.pumpAndSettle();
    expect(card(tester).topic, OnboardingTopic.newEpisodes);
    expect(card(tester).media.id, isNot(first));

    await tester.tap(find.text('Compare'));
    await tester.pumpAndSettle();
    expect(find.text('93%'), findsOneWidget);
  });

  testWidgets('names the title in English when it has such a name', (
    tester,
  ) async {
    await pumpSlides(tester, reducedMotion: true);
    final names = <int, String>{};
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('New episodes'));
      await tester.pumpAndSettle();
      final media = card(tester).media;
      final english = find.text('English ${media.id}').evaluate().isNotEmpty;
      final preferred = find.text('Title ${media.id}').evaluate().isNotEmpty;
      expect(english, isNot(preferred));
      names[media.id] = english ? 'english' : 'preferred';
    }
    expect(names, hasLength(3));
    expect(names[1], 'english');
    expect(names[2], 'preferred');
  });

  testWidgets('a sideways swipe changes the slide', (tester) async {
    await pumpSlides(tester, reducedMotion: true);
    await tester.fling(
      find.byType(OnboardingSlideCard),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(card(tester).topic, OnboardingTopic.newEpisodes);
  });

  testWidgets('stays on its slide with reduced motion', (tester) async {
    await pumpSlides(tester, reducedMotion: true);
    await tester.pump(const Duration(seconds: 20));
    expect(card(tester).topic, OnboardingTopic.track);
  });

  testWidgets('no picture is fetched while the app is out of sight', (
    tester,
  ) async {
    final binding = tester.binding;
    // Without what other tests asked for.
    binding.imageCache
      ..clear()
      ..clearLiveImages();
    await pumpSlides(tester);
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
    // None ever arrives in a test: each one asked for stays pending.
    int asked() => binding.imageCache.pendingImageCount;
    final before = asked();

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 20));
    expect(asked(), before);

    binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 5));
    expect(asked(), greaterThan(before), reason: 'the next slide is coming');
  });

  testWidgets('creating an account opens AniList', (tester) async {
    final launcher = FakeLauncher();
    final original = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = launcher;
    addTearDown(() => UrlLauncherPlatform.instance = original);

    await pumpSlides(tester);
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(launcher.opened, ['https://anilist.co/signup']);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits small screens and large text in $locale', (tester) async {
      await pumpSlides(tester, locale: locale, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      await pumpSlides(tester, locale: locale, textScale: 1.6);
      expect(tester.takeException(), isNull);
    });
  }
}

class _SlowSignInRepository extends FakeAuthRepository {
  final release = Completer<void>();

  @override
  Future<UserProfile> signInWithToken(String token) async {
    await release.future;
    return super.signInWithToken(token);
  }
}
