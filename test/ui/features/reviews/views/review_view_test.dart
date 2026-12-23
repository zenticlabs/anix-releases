import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/reviews/view_models/review_view_model.dart';
import 'package:anix/ui/features/reviews/view_models/reviews_view_model.dart';
import 'package:anix/ui/features/reviews/views/review_view.dart';
import 'package:anix/ui/features/reviews/views/reviews_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/fake_auth.dart';
import '../../../../helpers/fake_review_repository.dart';

const _media = Media(
  id: 1,
  type: MediaType.anime,
  title: MediaTitle(userPreferred: 'Frieren'),
);

Widget _app(Widget home, {double textScale = 1}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: AppTheme.build(preset: AppAccentPreset.anilistCrisp),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: home,
);

void main() {
  late FakeReviewRepository repository;
  late AuthViewModel auth;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = FakeReviewRepository();
  });

  Future<ReviewViewModel> open(
    WidgetTester tester, {
    bool signedIn = true,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    auth = AuthViewModel(
      authRepository: signedIn
          ? SignedInAuthRepository()
          : FakeAuthRepository(),
      enableDeepLinks: false,
    );
    addTearDown(auth.dispose);
    await auth.initialize();
    final viewModel = ReviewViewModel(
      repository: repository,
      authViewModel: auth,
      review: sampleReview(5),
      mediaId: 1,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await tester.pumpWidget(
      _app(
        ReviewView(viewModel: viewModel, media: _media),
        textScale: textScale,
      ),
    );
    await tester.pump();
    return viewModel;
  }

  void tapSpan(WidgetTester tester, String text) {
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && (span.text ?? '').contains(text)) {
          (span.recognizer! as TapGestureRecognizer).onTap!();
          return false;
        }
        return true;
      });
    }
  }

  testWidgets('a spoiler stays covered until tapped', (tester) async {
    repository.body =
        "<p>So <span class='markdown_spoiler'><span>he <b>dies</b></span>"
        '</span>.</p>';
    await open(tester);

    expect(find.textContaining('dies', findRichText: true), findsNothing);
    tapSpan(tester, 'Spoiler');
    await tester.pump();
    expect(find.textContaining('So he dies.', findRichText: true), findsOne);
  });

  testWidgets('votes at once, takes it back, and undoes a refused one', (
    tester,
  ) async {
    await open(tester);

    await tester.tap(find.byTooltip('I liked it'));
    await tester.pump();
    expect(find.text('230 of 271 liked it'), findsOne);
    await tester.tap(find.byTooltip('I liked it'));
    await tester.pump();
    expect(find.text('229 of 270 liked it'), findsOne);
    expect(repository.sentVotes, [ReviewVote.liked, ReviewVote.none]);

    repository.error = const AniListException(AniListErrorCode.offline);
    await tester.tap(find.byTooltip("I didn't like it"));
    await tester.pump();
    await tester.pump();
    expect(find.text('229 of 270 liked it'), findsOne);
    expect(find.textContaining('onnection'), findsOne);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('a guest is asked to sign in to vote', (tester) async {
    await open(tester, signedIn: false);

    await tester.tap(find.byTooltip('I liked it'));
    await tester.pump();
    expect(repository.sentVotes, isEmpty);
    expect(find.textContaining('Sign in'), findsOne);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('the review and the list fit large text', (tester) async {
    repository.body =
        '<h1>Story</h1><ul><li>A long item that wraps over lines</li></ul>'
        '<blockquote>Quote</blockquote><hr><img src="https://a.b/c.png">';
    await open(tester, textScale: 1.6);
    expect(tester.takeException(), isNull);

    final list = ReviewsViewModel(repository: repository, mediaId: 1);
    addTearDown(list.dispose);
    await list.load();
    await tester.pumpWidget(
      _app(ReviewsView(viewModel: list, media: _media), textScale: 1.6),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Summary 1'), findsOne);
    expect(tester.takeException(), isNull);
  });
}
