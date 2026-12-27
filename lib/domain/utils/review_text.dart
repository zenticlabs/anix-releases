import 'package:anix/domain/utils/anilist_text_cleaner.dart';

enum ReviewBlockKind { paragraph, heading, quote, listItem, rule }

/// Something shown in a text: the files are on other people's servers, so
/// reviews only link to them.
enum ReviewMedia { image, video }

/// A stretch of text with one look.
class ReviewSpan {
  const ReviewSpan(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.struck = false,
    this.link,
    this.media,
    this.mediaWidth,
    this.spoiler,
  });

  final String text;
  final bool bold;
  final bool italic;
  final bool struck;

  /// Where it leads, when it is a link or a [media].
  final String? link;

  /// Set when this stands for a picture or video; [text] is then empty.
  final ReviewMedia? media;

  /// How wide the author made the picture, when they did.
  final double? mediaWidth;

  /// Which hidden passage it belongs to, counted along the review; null when
  /// it isn't a spoiler.
  final int? spoiler;

  ReviewSpan withText(String text) => ReviewSpan(
    text,
    bold: bold,
    italic: italic,
    struck: struck,
    link: link,
    media: media,
    mediaWidth: mediaWidth,
    spoiler: spoiler,
  );
}

/// A paragraph, heading, quote, list item or divider of a review.
class ReviewBlock {
  const ReviewBlock(
    this.kind,
    this.spans, {
    this.isCentered = false,
    this.marker,
  });

  final ReviewBlockKind kind;
  final List<ReviewSpan> spans;
  final bool isCentered;

  /// "•" or "2." before a list item.
  final String? marker;
}

/// Reads the HTML AniList makes of a review, or of the text about a
/// character. The authors' own tags are in it,
/// often unclosed or badly nested, so nothing here expects a proper tree.
List<ReviewBlock> parseReviewHtml(String html) =>
    html.trim().isEmpty ? const [] : _ReviewReader().read(html);

/// The words of [blocks] on one line, without pictures nor what a spoiler
/// hides.
String plainReviewText(List<ReviewBlock> blocks) => [
  for (final block in blocks)
    [
      for (final span in block.spans)
        if (span.spoiler == null && span.media == null) span.text,
    ].join(),
].join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();

class _ReviewReader {
  static final RegExp _token = RegExp(
    r'''<!--[\s\S]*?-->|<(/?)([a-zA-Z][a-zA-Z0-9]*)((?:"[^"]*"|'[^']*'|[^>"'])*)>|[^<]+|<''',
  );

  /// `[text]()`, a trick for coloring text on the site.
  static final RegExp _emptyLink = RegExp(r'\[([^\[\]]*)\]\(\)');

  /// A Markdown link or picture: inside the authors' own tags AniList leaves
  /// them as typed.
  static final RegExp _typedLink = RegExp(
    r'\[([^\[\]]+)\]\((https?://[^)\s]+)\)',
  );
  static final RegExp _typedImage = RegExp(
    r'img(\d*)%?\((https?://[^)\s]+)\)',
    caseSensitive: false,
  );

  /// The mark of a heading, typed there too.
  static final RegExp _typedHeading = RegExp(r'^\s*#{1,6}(\s+|$)');

  /// An indented or fenced passage, nearly always by accident: AniList then
  /// leaves the tags in it as text, a spoiler's too.
  static final RegExp _code = RegExp(
    r'<pre>\s*<code[^>]*>([\s\S]*?)</code>\s*</pre>',
  );

  /// The passage as the author meant it.
  static String _uncoded(String code) => decodeHtmlEntities(code)
      .replaceAll(_marks, '')
      .replaceAll('~!', '<spoiler>')
      .replaceAll('!~', '</spoiler>')
      .replaceAll('~~~', '')
      .replaceAll(RegExp(r'\s*\n\s*'), '<br>');

  static final RegExp _marks = RegExp(r'__+|\*\*+');
  static final RegExp _spaces = RegExp(r'[ \t\r\n\f]+');

  final List<ReviewBlock> _blocks = [];
  List<ReviewSpan> _spans = [];

  int _bold = 0;
  int _italic = 0;
  int _struck = 0;
  int _center = 0;
  int _quote = 0;
  bool _heading = false;
  bool _inVideo = false;
  String? _link;
  String? _marker;

  /// The next number of each open list; null for a bulleted one.
  final List<int?> _lists = [];

  /// Of each open `<span>`, whether it hides a spoiler.
  final List<bool> _openSpans = [];
  int _spoilerDepth = 0;
  int _spoilers = 0;

  List<ReviewBlock> read(String html) {
    final source = html
        .replaceAllMapped(_code, (m) => _uncoded(m.group(1)!))
        .replaceAllMapped(_emptyLink, (m) => m.group(1)!)
        .replaceAllMapped(
          _typedImage,
          (m) => "<img width='${m[1]}' src='${m[2]}'>",
        )
        .replaceAllMapped(_typedLink, (m) => "<a href='${m[2]}'>${m[1]}</a>");
    for (final token in _token.allMatches(source)) {
      final tag = token.group(2)?.toLowerCase();
      if (tag != null) {
        _onTag(
          tag,
          token.group(3) ?? '',
          isClosing: token.group(1)!.isNotEmpty,
        );
      } else if (!token.group(0)!.startsWith('<!--')) {
        _onText(token.group(0)!);
      }
    }
    _endBlock();
    return _blocks;
  }

  void _onText(String raw) {
    // Inside a video there is only the note for old browsers.
    if (_inVideo) return;
    // Centered text keeps its line breaks as typed, instead of as tags.
    if (_center > 0 && raw.contains('\n')) {
      final lines = raw.split('\n');
      final startsAfterBreak =
          _spans.isNotEmpty && _spans.last.text.endsWith('\n');
      for (final (i, line) in lines.indexed) {
        if (i > 0 &&
            !(i == 1 && lines.first.trim().isEmpty && startsAfterBreak)) {
          _onTag('br', '', isClosing: false);
        }
        _onText(line);
      }
      return;
    }
    // Markdown inside the authors' own tags comes as they typed it.
    var text = decodeHtmlEntities(
      raw.replaceAll(_spaces, ' ').replaceAll(_marks, ''),
    );
    if (_atLineStart) {
      text = text.replaceFirst(_typedHeading, '').trimLeft();
    }
    if (text.isEmpty) return;
    _add(text);
  }

  bool get _atLineStart {
    if (_spans.isEmpty) return true;
    final last = _spans.last;
    return last.media == null &&
        (last.text.endsWith('\n') || last.text.endsWith(' '));
  }

  void _add(
    String text, {
    ReviewMedia? media,
    double? mediaWidth,
    String? link,
  }) => _spans.add(
    ReviewSpan(
      text,
      bold: _bold > 0,
      italic: _italic > 0,
      struck: _struck > 0,
      link: link ?? _link,
      media: media,
      mediaWidth: mediaWidth,
      spoiler: _spoilerDepth > 0 ? _spoilers : null,
    ),
  );

  void _addMedia(ReviewMedia media, String? url, {double? width}) {
    final link = _webLink(url);
    if (link != null) {
      _add('', media: media, mediaWidth: width, link: link);
    }
  }

  void _onTag(String tag, String attributes, {required bool isClosing}) {
    int step(int depth) => isClosing ? (depth > 0 ? depth - 1 : 0) : depth + 1;

    switch (tag) {
      case 'b' || 'strong':
        _bold = step(_bold);
      case 'i' || 'em':
        _italic = step(_italic);
      case 'del' || 's' || 'strike':
        _struck = step(_struck);
      case 'a':
        _link = isClosing ? null : _webLink(_attribute(attributes, 'href'));
      case 'br':
        // At most one empty line in a row; more is only spacing.
        if (_spans.isNotEmpty && !_spans.last.text.endsWith('\n\n')) {
          _add('\n');
          _joinBreaks();
        }
      case 'center':
        _endBlock();
        _center = step(_center);
      case 'h1' || 'h2' || 'h3' || 'h4' || 'h5' || 'h6':
        _endBlock();
        _heading = !isClosing;
      case 'blockquote':
        _endBlock();
        _quote = step(_quote);
      case 'ul' || 'ol':
        _endBlock();
        if (!isClosing) {
          _lists.add(tag == 'ol' ? 1 : null);
        } else if (_lists.isNotEmpty) {
          _lists.removeLast();
        }
      case 'li':
        _endBlock();
        _marker = isClosing ? null : _nextMarker();
      case 'hr':
        _endBlock();
        if (_blocks.isNotEmpty && _blocks.last.kind != ReviewBlockKind.rule) {
          _blocks.add(const ReviewBlock(ReviewBlockKind.rule, []));
        }
      case 'div':
        _endBlock();
        if (_attribute(attributes, 'class') == 'youtube') {
          _addMedia(ReviewMedia.video, _youtube(_attribute(attributes, 'id')));
        }
      case 'p' || 'pre':
        _endBlock();
      case 'img':
        final width = double.tryParse(
          (_attribute(attributes, 'width') ?? '').replaceFirst('px', ''),
        );
        _addMedia(
          ReviewMedia.image,
          _attribute(attributes, 'src'),
          width: width != null && width > 0 ? width : null,
        );
      case 'video':
        _inVideo = !isClosing;
        _addMedia(ReviewMedia.video, _attribute(attributes, 'src'));
      case 'source':
        _addMedia(ReviewMedia.video, _attribute(attributes, 'src'));
      case 'span':
        if (!isClosing) {
          _openSpan(
            hides:
                _attribute(attributes, 'class')?.contains('spoiler') ?? false,
          );
        } else if (_openSpans.isNotEmpty && _openSpans.removeLast()) {
          _spoilerDepth--;
        }
      case 'spoiler':
        if (!isClosing) {
          if (_spoilerDepth == 0) _spoilers++;
          _spoilerDepth++;
        } else if (_spoilerDepth > 0) {
          _spoilerDepth--;
        }
    }
  }

  void _openSpan({required bool hides}) {
    _openSpans.add(hides);
    if (!hides) return;
    if (_spoilerDepth == 0) _spoilers++;
    _spoilerDepth++;
  }

  String? _nextMarker() {
    if (_lists.isEmpty) return '•';
    final number = _lists.last;
    if (number == null) return '•';
    _lists.last = number + 1;
    return '$number.';
  }

  /// Makes the break just added part of the text before it, so [_onTag] can
  /// tell how many there are in a row.
  void _joinBreaks() {
    if (_spans.length < 2) return;
    final before = _spans[_spans.length - 2];
    if (before.media != null) return;
    // A covered spoiler would take the break after it along.
    if (before.spoiler != _spans.last.spoiler) return;
    _spans
      ..removeLast()
      ..last = before.withText('${before.text.trimRightSpaces()}\n');
  }

  void _endBlock() {
    final spans = _trimmed(_spans);
    _spans = [];
    if (spans.isEmpty) return;
    // Some write the whole review as a heading.
    final length = spans.fold(0, (sum, span) => sum + span.text.length);
    final kind = _heading && length <= _longHeading
        ? ReviewBlockKind.heading
        : _marker != null
        ? ReviewBlockKind.listItem
        : _quote > 0
        ? ReviewBlockKind.quote
        : ReviewBlockKind.paragraph;
    final parts = kind == ReviewBlockKind.paragraph
        ? _readableParts(spans)
        : [spans];
    for (final part in parts) {
      _blocks.add(
        ReviewBlock(
          kind,
          part,
          isCentered: _center > 0,
          marker: kind == ReviewBlockKind.listItem ? _marker : null,
        ),
      );
    }
    // Only the first paragraph of an item has the marker.
    if (_marker != null) _marker = '';
  }

  /// Paragraphs up to this long stay as the author wrote them.
  static const int _longParagraph = 420;
  static const int _longHeading = 200;
  static const int _partLength = 240;
  static const int _lastPartLength = 120;

  /// A line break, or the end of a sentence: not "Mr. X" or "Monkey D. Luffy".
  static final RegExp _pause = RegExp(
    r'''\n+|(?<=[\p{Ll}\d)"”]{2})[.!?…]+["”’)]*\s+(?=["“‘(]?\p{Lu})|(?<=\p{Ll}{3})(?<!etc)[.!?]+["”’)]*\s+(?=\p{Ll})|(?<=\p{Ll} )[.!?]+\s+(?=\p{Lu})|(?<=\p{Ll}{2})[.!?](?=\p{Lu}\p{Ll})''',
    unicode: true,
  );

  /// Many reviews are one paragraph that fills the phone several times: a
  /// long one is cut into parts, between sentences, to give the eyes a rest.
  static List<List<ReviewSpan>> _readableParts(List<ReviewSpan> spans) {
    var left = spans.fold(0, (sum, span) => sum + span.text.length);
    if (left <= _longParagraph) return [spans];
    final parts = <List<ReviewSpan>>[];
    var part = <ReviewSpan>[];
    var length = 0;
    for (final span in spans) {
      var start = 0;
      // Never inside a link or a spoiler, which would then show twice.
      if (span.link == null && span.spoiler == null) {
        for (final pause in _pause.allMatches(span.text)) {
          final size = pause.end - start;
          if (length + size < _partLength || left - size < _lastPartLength) {
            continue;
          }
          part.add(span.withText(span.text.substring(start, pause.end)));
          parts.add(_trimmed(part));
          part = [];
          length = 0;
          left -= size;
          start = pause.end;
        }
      }
      final rest = span.text.substring(start);
      if (rest.isNotEmpty || span.media != null) {
        part.add(span.withText(rest));
      }
      length += rest.length;
      left -= rest.length;
    }
    final last = _trimmed(part);
    return [...parts, if (last.isNotEmpty) last];
  }

  static List<ReviewSpan> _trimmed(List<ReviewSpan> spans) {
    final result = [...spans];
    while (result.isNotEmpty && result.last.media == null) {
      final text = result.last.text.trimRight();
      if (text.isNotEmpty) {
        result.last = result.last.withText(text);
        break;
      }
      result.removeLast();
    }
    return result;
  }

  static String? _attribute(String attributes, String name) {
    final match = RegExp(
      '(?:^|\\s)$name\\s*=\\s*(?:"([^"]*)"|\'([^\']*)\'|([^\\s"\']+))',
      caseSensitive: false,
    ).firstMatch(attributes);
    final value = match?.group(1) ?? match?.group(2) ?? match?.group(3);
    return value == null ? null : decodeHtmlEntities(value).trim();
  }

  static String? _youtube(String? id) {
    if (id == null || id.isEmpty) return null;
    return id.startsWith('http') ? id : 'https://youtu.be/$id';
  }

  /// [url] when it is a web page: what people write may be anything.
  static String? _webLink(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    final isWeb =
        uri != null &&
        (uri.isScheme('https') || uri.isScheme('http')) &&
        uri.host.isNotEmpty;
    return isWeb ? url : null;
  }
}

extension on String {
  String trimRightSpaces() => replaceFirst(RegExp(r' +$'), '');
}
