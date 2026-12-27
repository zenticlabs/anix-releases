import 'package:anix/core/config/app_config.dart';
import 'package:app_links/app_links.dart';

/// The links of the QR that lets a phone moderate AniX's forum.
class PairingLinkService {
  const PairingLinkService();

  static final RegExp _code = RegExp(r'^[\w-]{43}$');

  /// The code in [uri], when it is such a link.
  static String? codeOf(Uri uri) {
    final link = Uri.parse(AppConfig.aniXPairingUri);
    return uri.scheme == link.scheme &&
            uri.host == link.host &&
            uri.path == link.path &&
            _code.hasMatch(uri.fragment)
        ? uri.fragment
        : null;
  }

  /// The link that opened the app, then the ones that come while it is open.
  Stream<String> get codes async* {
    try {
      final links = AppLinks();
      final first = await links.getInitialLink();
      if (first != null && codeOf(first) != null) yield codeOf(first)!;
      await for (final uri in links.uriLinkStream) {
        if (codeOf(uri) case final code?) yield code;
      }
    } catch (_) {
      // No links on this platform, or in tests.
    }
  }
}
