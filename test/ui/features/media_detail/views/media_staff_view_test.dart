import 'package:anix/ui/features/media_detail/view_models/media_staff_view_model.dart';
import 'package:anix/ui/features/media_detail/views/media_staff_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_credit_repository.dart';

void main() {
  testWidgets('someone with two jobs comes once for each', (tester) async {
    final viewModel = MediaStaffViewModel(
      repository: FakeCreditRepository(),
      mediaId: 1,
    );
    addTearDown(viewModel.dispose);
    await viewModel.load();
    await viewModel.loadMore();
    await tester.pumpWidget(
      MaterialApp(home: MediaStaffView(viewModel: viewModel, mediaId: 1)),
    );
    expect(find.text('Keiichirou Saitou'), findsNWidgets(2));
    expect(find.text('Job 2'), findsOneWidget);
  });
}
