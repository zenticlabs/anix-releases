import 'package:anix/domain/models/media_link.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _link(
  String site, {
  String? url,
  String type = 'STREAMING',
  String? language,
  String? notes,
  bool isDisabled = false,
}) => {
  'site': site,
  'url': url ?? 'https://example.com/$site',
  'type': type,
  'language': language,
  'notes': notes,
  'isDisabled': isDisabled,
};

void main() {
  test('keeps only working places to watch, once each', () {
    final links = MediaLink.streamingFromJson([
      _link('Official', type: 'INFO'),
      _link('Twitter', type: 'SOCIAL'),
      _link('Crunchyroll'),
      _link('Crunchyroll'),
      _link('Gone', isDisabled: true),
      _link('YouTube', notes: 'Channel'),
      _link('Script', url: 'javascript:alert(1)'),
      _link('YouTube', url: 'https://example.com/list', notes: 'Muse Asia'),
    ]);

    expect(links.map((l) => l.url), [
      'https://example.com/Crunchyroll',
      'https://example.com/list',
    ]);
    expect(links.last.note, 'Muse Asia');
  });

  test('puts the languages the reader understands first', () {
    final links = MediaLink.streamingFromJson([
      _link('Piccoma', language: 'Japanese'),
      _link('Viz', language: 'English'),
      _link('Panini', language: 'Portuguese'),
      _link('Netflix'),
    ]);

    expect(MediaLink.sortedFor(links, 'pt').map((l) => l.site), [
      'Panini',
      'Netflix',
      'Viz',
      'Piccoma',
    ]);
  });
}
