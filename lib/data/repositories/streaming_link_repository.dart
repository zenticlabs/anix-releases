import 'package:anix/data/services/link_redirect_service.dart';
import 'package:anix/domain/models/media_link.dart';

/// Where a title can be watched, at addresses the sites' apps open.
class StreamingLinkRepository {
  StreamingLinkRepository({required this._service});

  /// The page opens as it is after this: nobody waits long for a tap.
  static const Duration _patience = Duration(seconds: 2);

  final LinkRedirectService _service;
  final Map<String, String> _found = {};

  /// The address to open for [url]. Most of AniList's Crunchyroll links are
  /// old ones that only a browser takes; the site knows the new one.
  Future<String> openableUrl(String url) async {
    if (!MediaLink.isOldCrunchyroll(url)) return url;
    if (_found[url] case final known?) return known;
    try {
      final current = await _service
          .follow(Uri.parse(url))
          .map((uri) => uri.toString())
          .firstWhere(MediaLink.isCrunchyrollTitle, orElse: () => url)
          .timeout(_patience);
      if (current != url) _found[url] = current;
      return current;
    } catch (_) {
      // Offline or refused: the browser shows the site, or its own error.
      return url;
    }
  }

  void close() => _service.close();
}
