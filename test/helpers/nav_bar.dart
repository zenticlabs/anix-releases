import 'package:anix/ui/features/home/views/widgets/main_nav_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The bottom bar's tab [index].
Finder navTab(int index) => find.descendant(
  of: find.byType(MainNavBar),
  matching: find.byKey(ValueKey(index)),
);
