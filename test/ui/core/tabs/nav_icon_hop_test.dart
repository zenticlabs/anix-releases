import 'package:anix/ui/core/tabs/nav_icon_hop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<double Function(IconData)> pumpBar(
    WidgetTester tester, {
    bool still = false,
  }) async {
    var index = 0;
    NavigationDestination tab(int i, IconData icon, IconData selected) =>
        NavigationDestination(
          icon: NavIconHop(isSelected: index == i, child: Icon(icon)),
          selectedIcon: NavIconHop(
            isSelected: index == i,
            child: Icon(selected),
          ),
          label: '$i',
        );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              bottomNavigationBar: NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (i) => setState(() => index = i),
                destinations: [
                  tab(0, Icons.home_outlined, Icons.home),
                  tab(1, Icons.person_outline, Icons.person),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return (icon) => tester.getCenter(find.byIcon(icon)).dy;
  }

  testWidgets('the icon of the tab that opens hops, then rests', (
    tester,
  ) async {
    final y = await pumpBar(tester);
    final rest = y(Icons.person_outline);
    final other = y(Icons.home);
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(y(Icons.person), closeTo(rest - NavIconHop.height, 0.5));
    expect(y(Icons.home_outlined), other);
    await tester.pumpAndSettle();
    expect(y(Icons.person), rest);
  });

  testWidgets('it stays still with reduced motion', (tester) async {
    final y = await pumpBar(tester, still: true);
    final rest = y(Icons.person_outline);
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(y(Icons.person), rest);
  });
}
