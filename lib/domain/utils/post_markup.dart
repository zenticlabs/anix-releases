/// The marks AniList reads in what people write.
enum PostMark { bold, italic, link, spoiler }

/// A text and what is selected in it; a cursor when both ends are the same.
typedef MarkedText = ({String text, int start, int end});

/// Puts [mark] around the selection of [from], or where the cursor is, and
/// leaves selected what the person still has to write.
MarkedText addPostMark(MarkedText from, PostMark mark) {
  final before = from.text.substring(0, from.start);
  final selected = from.text.substring(from.start, from.end);
  final after = from.text.substring(from.end);
  if (mark == PostMark.link) {
    const scheme = 'https://';
    final isAddress = RegExp(r'^https?://\S+$').hasMatch(selected);
    final label = isAddress ? '' : selected;
    final address = isAddress ? selected : scheme;
    final cursor = label.isEmpty
        ? before.length + 1
        : before.length + label.length + 3 + scheme.length;
    return (
      text: '$before[$label]($address)$after',
      start: cursor,
      end: cursor,
    );
  }
  final (open, close) = switch (mark) {
    PostMark.bold => ('__', '__'),
    PostMark.italic => ('_', '_'),
    _ => ('~!', '!~'),
  };
  final start = before.length + open.length;
  return (
    text: '$before$open$selected$close$after',
    start: start,
    end: start + selected.length,
  );
}
