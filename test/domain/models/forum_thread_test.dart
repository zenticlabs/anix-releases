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

  test('names the title a release discussion is about', () {
    String work(String title) => ForumThread(
      id: 1,
      title: title,
      user: const SocialUserSummary(id: 1, name: 'a'),
    ).workTitle;
    expect(work('[Spoilers] Frieren - Episode 3 Discussion '), 'Frieren');
    expect(work('Ace II - Episode 12 (Finale) Discussion'), 'Ace II');
    expect(work('Spirit Circle | Episodes 1-7 Discussion'), 'Spirit Circle');
    expect(work('Magic Repo Man - Episode 12 Disscusion'), 'Magic Repo Man');
    expect(work('[Spoilers] Kill - Movie Discussion'), 'Kill');
    expect(work('Episode 3 Discussion'), 'Episode 3 Discussion');
  });

  test('a listed one keeps its post to read, and how it begins', () {
    ForumThread listed(String title, {int category = 7}) =>
        ForumThread.tryParse({
          'id': 1,
          'title': title,
          'body': '<h1>Hi</h1><p>The <b>first</b> words.</p>',
          'categories': [
            {'id': category},
          ],
        }, isListed: true)!;
    final thread = listed('Is it good?');
    expect(thread.excerpt, 'The first words.');
    expect((thread.hasBody, thread.blocks.isEmpty), (false, true));
    expect(thread.opened.hasBody, isTrue);
    expect(thread.opened.blocks, hasLength(2));
    // What may tell what happens stays out of the list.
    expect(listed('[Spoilers] The end').excerpt, isEmpty);
    expect(listed('Episode 3 Discussion', category: 5).excerpt, isEmpty);
  });
}
