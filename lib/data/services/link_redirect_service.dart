import 'package:http/http.dart' as http;

/// Asks a site where one of its old addresses leads now.
class LinkRedirectService {
  LinkRedirectService({http.Client? client})
    : _client = client ?? http.Client();

  static const int _maxSteps = 3;

  final http.Client _client;

  /// The addresses [url] goes through, only their headers read.
  Stream<Uri> follow(Uri url) async* {
    var current = url;
    for (var step = 0; step < _maxSteps; step++) {
      final response = await _client.send(
        http.Request('HEAD', current)..followRedirects = false,
      );
      // Frees the connection.
      await response.stream.drain<void>();
      final location = response.headers['location'];
      if (!response.isRedirect || location == null) return;
      current = current.resolve(location);
      yield current;
    }
  }

  void close() => _client.close();
}
