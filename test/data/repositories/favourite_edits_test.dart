import 'package:anix/data/repositories/favourite_edits.dart';
import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an old answer from AniList does not undo what was just set', () {
    var now = DateTime(2026, 12, 23, 12);
    final graphql = AniListGraphqlService()..sessionToken = 'me';
    addTearDown(graphql.close);
    final edits = FavouriteEdits(graphql, now: () => now);
    const old = {'id': 7, 'isFavourite': false};
    bool shown() => edits.applyTo(old, 'Staff', 7)['isFavourite']! as bool;

    expect(edits.justSet('Staff', 7), isNull);
    expect(shown(), isFalse);
    edits.add('Staff', 7, favourite: true);
    expect(edits.justSet('Staff', 7), isTrue);
    expect(shown(), isTrue);
    expect(edits.justSet('Character', 7), isNull);

    // Another account never sees it.
    graphql.sessionToken = 'someone else';
    expect(shown(), isFalse);
    graphql.sessionToken = 'me';

    // Later it asks again before toggling, then forgets it.
    now = now.add(const Duration(minutes: 5));
    expect(edits.justSet('Staff', 7), isNull);
    expect(shown(), isTrue);
    now = now.add(const Duration(minutes: 10));
    expect(shown(), isFalse);
  });
}
