import 'package:anix/domain/models/episode_alert.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an airing node, preferring the known title', () {
    final json = {
      'episode': 7,
      'airingAt': 1700000000,
      'media': {
        'id': 42,
        'title': {'userPreferred': '', 'romaji': 'Sousou no Frieren'},
      },
    };
    final alert = EpisodeAlert.fromJson(json)!;
    expect(alert.title, 'Sousou no Frieren');
    expect(alert.episode, 7);
    expect(alert.airingAt, DateTime.utc(2023, 11, 14, 22, 13, 20));
    expect(alert.notificationId, 42007);

    final known = EpisodeAlert.fromJson(json, titles: {42: 'Frieren'})!;
    expect(known.title, 'Frieren');
  });

  test('skips nodes with missing fields', () {
    expect(EpisodeAlert.fromJson({'episode': 1}), isNull);
    expect(
      EpisodeAlert.fromJson({
        'episode': 1,
        'airingAt': 1,
        'media': {'id': 1},
      }),
      isNull,
    );
  });
}
