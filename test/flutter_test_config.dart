import 'dart:async';

import 'package:intl/date_symbol_data_local.dart';

/// The app gets its date names from `flutter_localizations`; bare
/// `MaterialApp`s in tests have none.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await initializeDateFormatting();
  await testMain();
}
