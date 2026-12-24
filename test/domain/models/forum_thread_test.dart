import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads which episode or chapter a discussion is about', () {
    ({int from, int? to})? part(String title) => ForumThread(
      id: 1,
      title: title,
      user: const SocialUserSummary(id: 1, name: 'a'),
    ).part;
    expect(part('[Spoilers] Frieren - Episode 3 Discussion'), (
      from: 3,
      to: null,
    ));
    expect(part('Frieren - Episodes 1-4 Discussion'), (from: 1, to: 4));
    expect(part('Berserk - Chapter 380 Discussion'), (from: 380, to: null));
    expect(part('Is it worth watching?'), isNull);
  });
}
