import 'package:anix/ui/features/media_detail/view_models/media_characters_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_characters_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_credit_repository.dart';

void main() {
  testWidgets('every character, voiced in the picked language', (tester) async {
    final viewModel = MediaCharactersViewModel(
      repository: FakeCreditRepository(),
      mediaId: 1,
      voiceLanguage: 'Japanese',
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await viewModel.loadMore();
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: 1.6,
          child: MediaCharactersView(viewModel: viewModel, mediaId: 1),
        ),
      ),
    );
    expect(find.text('Character 2'), findsOneWidget);
    expect(find.text('Seiyuu 2'), findsOneWidget);

    await tester.tap(find.text('Japanese'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Actor 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
