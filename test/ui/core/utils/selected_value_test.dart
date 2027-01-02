import 'package:anix/ui/core/utils/selected_value.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tells only when what it reads changes', () {
    final source = ValueNotifier((list: const [1], query: ''));
    addTearDown(source.dispose);
    var told = 0;
    final selected = SelectedValue(source, () => source.value.list)
      ..addListener(() => told++);

    source.value = (list: source.value.list, query: 'frieren');
    expect(told, 0);
    source.value = (list: const [1, 2], query: 'frieren');
    expect(told, 1);
    expect(selected.value, [1, 2]);

    selected.dispose();
    source.value = (list: const [3], query: '');
    expect(told, 1);
  });
}
