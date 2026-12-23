import 'package:anix/domain/utils/review_text.dart';
import 'package:flutter_test/flutter_test.dart';

String textOf(ReviewBlock block) => block.spans.map((s) => s.text).join();

void main() {
  test('reads paragraphs, headings, quotes, lists and dividers', () {
    final blocks = parseReviewHtml(
      '<h2>Story</h2>\n<p>One &amp; <strong>two</strong>.<br />\nThree</p>\n'
      '<hr><blockquote>\n<p>Quoted</p>\n</blockquote>\n'
      '<ol>\n<li>First</li>\n<li><p>Second</p><p>more</p></li>\n</ol>'
      '<ul><li>Loose</li></ul>',
    );

    expect(blocks.map((b) => b.kind), [
      ReviewBlockKind.heading,
      ReviewBlockKind.paragraph,
      ReviewBlockKind.rule,
      ReviewBlockKind.quote,
      ReviewBlockKind.listItem,
      ReviewBlockKind.listItem,
      ReviewBlockKind.listItem,
      ReviewBlockKind.listItem,
    ]);
    expect(textOf(blocks[1]), 'One & two.\nThree');
    expect(blocks[1].spans[1].bold, isTrue);
    expect(blocks[1].spans[2].bold, isFalse);
    expect(blocks.skip(4).map((b) => b.marker), ['1.', '2.', '', '•']);
  });

  test('a spoiler keeps its number through the styles inside it', () {
    final block = parseReviewHtml(
      "<p>He <span class='markdown_spoiler'><span>dies <b>twice</b>"
      '</span></span> and <Spoiler>lives</spoiler>.</p>',
    ).single;

    expect(block.spans.map((s) => s.spoiler), [null, 1, 1, null, 2, null]);
  });

  test('pictures and videos are only links, and only to web pages', () {
    final blocks = parseReviewHtml(
      "<center><img width='420' src='https://a.b/c.gif'></center>"
      "<img src='javascript:x'><p><a href='javascript:x'>odd</a></p>"
      "<video controls><source src='https://a.b/v.mp4'>Your browser</video>"
      "<div class='youtube' id='https://youtu.be/abc'></div>",
    );

    expect(blocks.first.isCentered, isTrue);
    expect(blocks.first.spans.single.link, 'https://a.b/c.gif');
    expect(textOf(blocks[1]), 'odd');
    expect(blocks[1].spans.single.link, isNull);
    expect(blocks.skip(2).expand((b) => b.spans).map((s) => s.link), [
      'https://a.b/v.mp4',
      'https://youtu.be/abc',
    ]);
  });

  test('survives tags left open, closed twice or cut', () {
    final blocks = parseReviewHtml(
      '</b></span></ul><h1>[<center>Hi</center>]()</h1><p>a<br><br><br>b'
      '<br></p><p><br></p> 1 < 2 <b',
    );

    expect(blocks.map(textOf), ['Hi', 'a\n\nb', '1 < 2 <b']);
    expect(parseReviewHtml('  '), isEmpty);
  });

  test('cuts a paragraph that fills the screen between its sentences', () {
    final sentence = 'Monkey D. Luffy ${'sails on and ' * 6}wins. ';
    final spoiler =
        "<span class='markdown_spoiler'><span>${sentence * 5}</span></span>";
    final blocks = parseReviewHtml('<p>${sentence * 12}$spoiler</p>');

    expect(blocks.length, greaterThan(3));
    for (final block in blocks) {
      expect(textOf(block), startsWith('Monkey D. Luffy'));
      expect(textOf(block), endsWith('wins.'));
    }
    expect(
      blocks.map(textOf).join(' '),
      (sentence * 17).trim(),
      reason: 'every word is still there',
    );
    expect(
      blocks.where((b) => b.spans.any((s) => s.spoiler != null)),
      hasLength(1),
    );
  });

  test('a passage AniList left as code still covers its spoilers', () {
    final blocks = parseReviewHtml(
      "<pre><code>One __bold__ thing\n&lt;span class='markdown_spoiler'&gt;"
      '&lt;span&gt;he dies&lt;/span&gt;&lt;/span&gt; ~!and she!~</code></pre>',
    );

    final spans = blocks.expand((b) => b.spans);
    expect(blocks.map(textOf).join(), 'One bold thing\nhe dies and she');
    expect(spans.where((s) => s.spoiler != null).map((s) => s.text), [
      'he dies',
      'and she',
    ]);
  });

  test('reads what centered text leaves as typed', () {
    final blocks = parseReviewHtml(
      '<center>## <a> **GIF** </a>\nThanks for the [nom](https://anilist.co/activity/1)<br>\nimg300(https://x.co/a.png)</center>',
    );
    final spans = [for (final block in blocks) ...block.spans];
    expect(
      spans.map((span) => span.text).join(),
      matches(RegExp(r'^GIF\s*\nThanks for the nom\n$')),
    );
    expect(
      spans.firstWhere((span) => span.text.trim() == 'nom').link,
      'https://anilist.co/activity/1',
    );
    expect(spans.last.media, ReviewMedia.image);
    expect(spans.last.mediaWidth, 300);
  });

  test('a line break after a spoiler is not hidden with it', () {
    final block = parseReviewHtml(
      "<p><span class='markdown_spoiler'><span>Secret</span></span><br />"
      '<br /><br />Bounty</p>',
    ).single;
    expect(
      [for (final span in block.spans) (span.text, span.spoiler != null)],
      [('Secret', true), ('\n\n', false), ('Bounty', false)],
    );
  });
}
