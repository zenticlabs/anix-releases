import 'package:anix/domain/utils/post_text.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:flutter_test/flutter_test.dart';

List<ReviewSpan> _spans(String text) => [
  for (final block in parsePostText(text)) ...block.spans,
];

void main() {
  test('reads the marks the reply sheet writes', () {
    final spans = _spans('a __bold__ and _slanted_ ~!hidden!~');
    expect(spans.singleWhere((s) => s.bold).text, 'bold');
    expect(spans.singleWhere((s) => s.italic).text, 'slanted');
    expect(spans.singleWhere((s) => s.spoiler != null).text, 'hidden');
  });

  test('links keep their address whole, marks and all', () {
    final typed = _spans('see https://a.com/some_file__x_y.png, ok');
    final link = typed.singleWhere((s) => s.link != null);
    expect(link.link, 'https://a.com/some_file__x_y.png');
    expect(link.text, 'https://a.com/some_file__x_y.png');
    expect(typed.any((s) => s.bold || s.italic), isFalse);
    expect(typed.last.text, ', ok');

    final named = _spans('[the site](https://a.com/?q=1&b=2)').single;
    expect((named.text, named.link), ('the site', 'https://a.com/?q=1&b=2'));
  });

  test('tags are only text, and other addresses lead nowhere', () {
    final spans = _spans(
      '<b>x</b> <img src="https://a.com/x.png"> [a](javascript:alert)',
    );
    expect(
      spans.map((s) => s.text).join(),
      '<b>x</b> <img src="https://a.com/x.png"> [a](javascript:alert)',
    );
    expect(spans.any((s) => s.bold || s.media != null), isFalse);
    expect(
      spans.map((s) => s.link).nonNulls.every((l) => l.startsWith('https://')),
      isTrue,
    );
  });

  test('keeps line breaks and names with underscores', () {
    expect(_spans('one\ntwo').map((s) => s.text).join(), 'one\ntwo');
    expect(_spans('my_user_name').single.text, 'my_user_name');
    expect(parsePostText('  \n '), isEmpty);
  });
}
