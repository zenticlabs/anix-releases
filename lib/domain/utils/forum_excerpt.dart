import 'package:anix/domain/utils/review_text.dart';

/// How a post begins, in one line of plain words, from its HTML: without its
/// headings and pictures, nor what a spoiler hides.
String forumExcerpt(String html) {
  final words = plainReviewText([
    for (final block in parseReviewHtml(_start(html)))
      if (block.kind != ReviewBlockKind.heading) block,
  ]);
  // A spoiler AniList left as typed, or as the code of one.
  final spoiler = words.indexOf(_openSpoiler);
  final shown = (spoiler < 0 ? words : words.substring(0, spoiler))
      .replaceAll(_typedTag, '')
      .trimRight();
  return shown.length <= _longest ? shown : shown.substring(0, _longest);
}

final _openSpoiler = RegExp('~!|<span class=.markdown_spoiler');

/// Code that shows as words, whole or cut at the end.
final _typedTag = RegExp(r'</?[a-z][^<>]*(>|$)', caseSensitive: false);

/// More than two lines of the widest card.
const int _longest = 220;

/// Some posts open with many pictures, but reading all of the longest (30 KB)
/// for two lines would slow the list.
const int _read = 2500;

String _start(String html) {
  if (html.length <= _read) return html;
  final start = html.substring(0, _read);
  final tag = start.lastIndexOf('<');
  return tag > start.lastIndexOf('>') ? start.substring(0, tag) : start;
}
