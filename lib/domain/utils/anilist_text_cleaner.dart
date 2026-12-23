/// Normalizes AniList HTML/markdown snippets into readable plain text.
String cleanAniListMarkup(String raw) {
  final cleaned = raw
      .replaceAll(RegExp(r'<!--[\s\S]*?-->'), '')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'</?[a-zA-Z][^>]*>'), '')
      .replaceAll('~!', '')
      .replaceAll('!~', '')
      .replaceAll('~~~', '');

  return decodeHtmlEntities(
    cleaned,
  ).replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
}

/// Turns `&amp;`, `&#39;` and the like into the characters they stand for.
String decodeHtmlEntities(String raw) {
  if (!raw.contains('&')) return raw;
  var cleaned = raw
      .replaceAll('&quot;', '"')
      .replaceAll('&ldquo;', '"')
      .replaceAll('&rdquo;', '"')
      .replaceAll('&rsquo;', "'")
      .replaceAll('&lsquo;', "'")
      .replaceAll('&#039;', "'")
      .replaceAll('&#39;', "'")
      .replaceAll('&apos;', "'")
      .replaceAll('&ndash;', '–')
      .replaceAll('&mdash;', '—')
      .replaceAll('&hellip;', '...')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');

  cleaned = cleaned.replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
    final code = int.tryParse(m.group(1) ?? '');
    if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
    return String.fromCharCode(code);
  });
  cleaned = cleaned.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
    final code = int.tryParse(m.group(1) ?? '', radix: 16);
    if (code == null || code <= 0 || code > 0x10FFFF) return m.group(0)!;
    return String.fromCharCode(code);
  });

  return cleaned.replaceAll('&amp;', '&');
}
