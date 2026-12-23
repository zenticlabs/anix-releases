import 'package:anix/domain/models/person_detail.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _person(int id) => {
  'id': id,
  'name': {'full': 'Person $id'},
};

void main() {
  test('each character once, each title with every job', () {
    final staff = StaffDetail.fromJson({
      ..._person(1),
      'primaryOccupations': ['Mangaka'],
      'characterMedia': {
        'edges': [
          {
            'node': {'id': 10},
            // AniList may leave empty places in the list.
            'characters': [_person(5), null],
          },
          {
            'node': {'id': 11},
            'characters': [_person(5), _person(6)],
          },
          {
            'characterRole': 'MAIN',
            'node': {'id': 12},
            'characters': [_person(7)],
          },
        ],
      },
      'staffMedia': {
        'edges': [
          for (final (id, role) in [
            (10, 'Original Creator'),
            (12, 'Story & Art'),
            (10, 'Executive Producer'),
            (10, 'Original Creator'),
          ])
            {
              'staffRole': role,
              'node': {'id': id},
            },
        ],
      },
    });
    expect(
      [for (final role in staff.roles) (role.character.id, role.media.id)],
      [(7, 12), (5, 10), (6, 11)],
    );
    expect(
      [for (final work in staff.works) (work.media.id, work.roles.join(', '))],
      [(10, 'Original Creator, Executive Producer'), (12, 'Story & Art')],
    );
    expect(staff.isVoiceActor, isFalse);
  });

  test('a voice actor of several titles comes once', () {
    final character = CharacterDetail.fromJson({
      ..._person(40),
      'favourites': 7,
      'media': {
        'edges': [
          for (final id in [1, 2])
            {
              'node': {'id': id},
              'voiceActors': [_person(9)],
            },
        ],
      },
    });
    expect([for (final media in character.media) media.id], [1, 2]);
    expect([for (final actor in character.voiceActors) actor.id], [9]);
    final liked = character.withFavourite(favourite: true);
    expect(liked.favourites, 8);
    expect(liked.voiceActors, hasLength(1));
    expect(liked.withFavourite(favourite: false).favourites, 7);
  });
}
