import 'package:anix/domain/utils/post_markup.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  MarkedText mark(String text, int start, int end, PostMark mark) =>
      addPostMark((text: text, start: start, end: end), mark);

  test('wraps the selection and keeps it selected', () {
    expect(mark('so good', 3, 7, PostMark.bold), (
      text: 'so __good__',
      start: 5,
      end: 9,
    ));
    expect(mark('good', 0, 4, PostMark.italic).text, '_good_');
  });

  test('opens a mark where the cursor is', () {
    expect(mark('He ', 3, 3, PostMark.spoiler), (
      text: 'He ~!!~',
      start: 5,
      end: 5,
    ));
  });

  test('a link waits for its text or its address', () {
    String at(MarkedText m) =>
        '${m.text.substring(0, m.start)}|${m.text.substring(m.end)}';
    expect(at(mark('', 0, 0, PostMark.link)), '[|](https://)');
    expect(at(mark('see this', 4, 8, PostMark.link)), 'see [this](https://|)');
    expect(
      at(mark('https://a.b/c', 0, 13, PostMark.link)),
      '[|](https://a.b/c)',
    );
  });
}
