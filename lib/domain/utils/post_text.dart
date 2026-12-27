import 'package:anix/domain/utils/review_text.dart';

/// Reads what people write in AniX's own forum: plain text with the marks of
/// `addPostMark` (bold, italic, link and spoiler) and web addresses. Tags
/// show as typed.
List<ReviewBlock> parsePostText(String text) {
  return parseReviewHtml(_html(text.trim()));
}

/// A link with its text, or an address by itself. The text reader would take
/// the marks inside an address as bold, so they go encoded.
final RegExp _link = RegExp(
  r'\[([^\[\]\n]+)\]\((https?://[^)\s]+)\)|(https?://[^\s<>]*[^\s<>.,;:!?)\]~_])',
);

String _html(String text) {
  final out = StringBuffer();
  var end = 0;
  for (final link in _link.allMatches(text)) {
    out.write(_marked(text.substring(end, link.start)));
    final address = _escaped(
      link[2] ?? link[3]!,
    ).replaceAll('_', '&#95;').replaceAll('*', '&#42;');
    out.write(
      "<a href='$address'>${link[1] == null ? address : _escaped(link[1]!)}</a>",
    );
    end = link.end;
  }
  out.write(_marked(text.substring(end)));
  return _spoilers(out.toString()).replaceAll('\n', '<br>');
}

String _marked(String text) => _escaped(text)
    .replaceAllMapped(RegExp(r'__(?=\S)(.+?)__'), (m) => '<b>${m[1]}</b>')
    .replaceAllMapped(
      RegExp(
        r'(?<![\p{L}\p{N}_])_(?=[^\s_])([^_\n]+)_(?![\p{L}\p{N}_])',
        unicode: true,
      ),
      (m) => '<i>${m[1]}</i>',
    );

/// After the links, so that a spoiler can hide one.
String _spoilers(String html) => html.replaceAllMapped(
  RegExp(r'~!([\s\S]+?)!~'),
  (m) => '<spoiler>${m[1]}</spoiler>',
);

String _escaped(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll("'", '&#39;')
    .replaceAll('"', '&quot;');
