import 'package:anix/domain/models/year_range.dart';
import 'package:anix/ui/core/widgets/year_range_field.dart';
import 'package:anix/ui/core/widgets/year_wheel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

void main() {
  final now = DateTime.now().year;

  testWidgets('the wheel reports the year rolled to', (tester) async {
    int? reported;
    await tester.pumpWidget(
      wrapCardForTest(
        child: YearWheel(
          value: 2015,
          min: 1907,
          max: 2027,
          onChanged: (y) => reported = y,
        ),
      ),
    );
    await tester.drag(
      find.byType(ListWheelScrollView),
      const Offset(0, -YearWheel.itemExtent),
    );
    await tester.pumpAndSettle();
    expect(reported, 2016);
  });

  Future<YearRange? Function()> pumpField(
    WidgetTester tester,
    YearRange? initial,
  ) async {
    var years = initial;
    await tester.pumpWidget(
      wrapCardForTest(
        textScale: 1.6,
        child: StatefulBuilder(
          builder: (context, setState) => YearRangeField(
            label: 'Year',
            value: years,
            min: 1907,
            max: now + 1,
            onChanged: (next) => setState(() => years = next),
          ),
        ),
      ),
    );
    return () => years;
  }

  testWidgets('picks "between" on two wheels and clears', (tester) async {
    final years = await pumpField(tester, const YearRange.single(2016));
    await tester.tap(find.text('2016'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(YearWheel), findsOneWidget);

    await tester.tap(find.text('Between'));
    await tester.pumpAndSettle();
    expect(find.byType(YearWheel), findsNWidgets(2));
    await tester.drag(
      find.byType(ListWheelScrollView).last,
      const Offset(0, -YearWheel.itemExtent),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(years(), const YearRange(2016, 2017));

    await tester.tap(find.text('2016 – 2017'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(years(), isNull);
  });

  testWidgets('"since" ends at the current year', (tester) async {
    final years = await pumpField(tester, null);
    await tester.tap(find.text('Any year'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Since'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(ListWheelScrollView),
      const Offset(0, YearWheel.itemExtent * 2),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(years(), YearRange(now - 2, now));
  });
}
