import 'package:anix/domain/utils/json_reading.dart';

/// An official site that streams an anime or publishes a manga.
class MediaLink {
  const MediaLink({
    required this.url,
    required this.site,
    this.language,
    this.note,
    this.colorHex,
    this.iconUrl,
  });

  final String url;
  final String site;

  /// AniList's English name of the only language it is in; null when the
  /// site has several.
  final String? language;

  /// Which part of the site, e.g. the YouTube channel's name.
  final String? note;
  final String? colorHex;

  /// The site's mark in white, made to sit on [colorHex].
  final String? iconUrl;

  static const _languageNames = {
    'en': 'English',
    'es': 'Spanish',
    'pt': 'Portuguese',
  };

  /// The places to watch or read among AniList's `externalLinks` ([json]):
  /// no news, social pages, dead links or a studio's whole channel.
  static List<MediaLink> streamingFromJson(
    Iterable<Map<String, dynamic>> json,
  ) {
    final urls = <String>{};
    return [
      for (final link in json)
        if (link.text('type') == 'STREAMING' &&
            !link.flag('isDisabled') &&
            link.text('notes').trim().toLowerCase() != 'channel' &&
            link.text('site').isNotEmpty &&
            _isWebAddress(link.text('url')) &&
            urls.add(link.text('url')))
          MediaLink(
            url: link.text('url'),
            site: link.text('site'),
            language: _filled(link.textOrNull('language')),
            note: _filled(link.textOrNull('notes')),
            colorHex: link.textOrNull('color'),
            iconUrl: _filled(link.textOrNull('icon')),
          ),
    ];
  }

  /// [links] with the ones a reader of [languageCode] understands first:
  /// several languages or theirs, then English, then the others.
  static List<MediaLink> sortedFor(List<MediaLink> links, String languageCode) {
    final own = _languageNames[languageCode];
    int rank(MediaLink link) => switch (link.language) {
      null => 0,
      final language when language == own => 0,
      'English' => 1,
      _ => 2,
    };
    return [
      for (var wanted = 0; wanted <= 2; wanted++)
        ...links.where((link) => rank(link) == wanted),
    ];
  }

  /// Whether [url] is Crunchyroll's page of a title or episode, which its app
  /// opens.
  static bool isCrunchyrollTitle(String url) =>
      _isCrunchyroll(url) && _crunchyrollTitle.hasMatch(Uri.parse(url).path);

  /// Whether [url] is one of its addresses of before ("/date-a-live"), which
  /// only the site still understands.
  static bool isOldCrunchyroll(String url) =>
      _isCrunchyroll(url) && !_crunchyrollTitle.hasMatch(Uri.parse(url).path);

  static final RegExp _crunchyrollTitle = RegExp(r'/(series|watch)/.');

  static bool _isCrunchyroll(String url) {
    final host = Uri.tryParse(url)?.host ?? '';
    return host == 'crunchyroll.com' || host == 'www.crunchyroll.com';
  }

  static String? _filled(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static bool _isWebAddress(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}
