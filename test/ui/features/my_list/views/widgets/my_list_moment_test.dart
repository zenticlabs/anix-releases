import 'package:anix/domain/models/list_moment.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_moment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/pump.dart';
import '../../../../../helpers/sample_entries.dart';

void main() {
  testWidgets('what is over waits to be seen before it leaves', (tester) async {
    final left = <ListMoment>[];
    Widget moment({required int episodes, required bool isOnScreen}) =>
        wrapScrollableCard(
          TickerMode(
            enabled: isOnScreen,
            child: MyListMoment(
              moment: NearlyDoneMoment(sampleEntry(), left: episodes),
              enters: () => false,
              onTap: (_) {},
              onRead: (_) {},
              onLeave: left.add,
            ),
          ),
        );
    await tester.pumpWidget(moment(episodes: 1, isOnScreen: false));
    // Finished from another tab.
    await tester.pumpWidget(moment(episodes: 0, isOnScreen: false));
    await tester.pump(MyListMoment.overTime * 2);
    expect(left, isEmpty);

    await tester.pumpWidget(moment(episodes: 0, isOnScreen: true));
    await tester.pump(MyListMoment.overTime);
    expect(left, hasLength(1));
  });
}
