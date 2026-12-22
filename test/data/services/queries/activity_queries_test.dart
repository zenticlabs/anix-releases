import 'package:anix/data/services/queries/activity_queries.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'SaveTextActivity mutation targets TextActivity directly without ListActivity spread',
    () {
      expect(
        ActivityQueries.saveTextActivityMutation,
        contains('SaveTextActivity'),
      );
      expect(
        ActivityQueries.saveTextActivityMutation,
        isNot(contains('... on ListActivity')),
      );
    },
  );
}
