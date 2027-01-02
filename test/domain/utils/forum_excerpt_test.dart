import 'package:anix/domain/utils/forum_excerpt.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('is the first words, without headings, pictures and spoilers', () {
    expect(
      forumExcerpt(
        '<h2>Rules</h2><img src="https://i.example/a.png"><p>Say <b>hi</b>.'
        '<br>Then ~!she dies!~</p>',
      ),
      'Say hi. Then',
    );
    expect(
      forumExcerpt("<p>So <span class='markdown_spoiler'><span>it"),
      isNot(contains('it')),
    );
    expect(
      forumExcerpt("<p>By me &lt;span class='markdown_spoiler'&gt;it</p>"),
      'By me',
    );
    expect(
      forumExcerpt('<p>&lt;b&gt;1 &lt; 2&lt;/b&gt; &amp; 3 &lt;i cl</p>'),
      '1 < 2 & 3',
    );
    expect(forumExcerpt(''), isEmpty);
  });

  test('reads only the start of a long one, never half a tag', () {
    final text = forumExcerpt(
      '<p>${'a' * 100}</p>${'<img src="https://i.example/pic.png">' * 400}',
    );
    expect(text, 'a' * 100);
    expect(forumExcerpt('<p>${'word ' * 900}</p>').length, lessThan(230));
  });
}
