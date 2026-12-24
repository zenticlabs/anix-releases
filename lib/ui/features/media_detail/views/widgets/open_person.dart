import 'package:anix/domain/models/media_credits.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:flutter/widgets.dart';

/// Opens the sheets of people credited in the title [mediaId], whose page is
/// open below.
Future<void> openCharacter(
  BuildContext context,
  MediaCharacter character,
  int mediaId,
) => AppRoutes.character(
  context,
  UserCharacterFavourite(
    id: character.id,
    name: character.name,
    imageUrl: character.imageUrl,
  ),
  fromMediaId: mediaId,
);

Future<void> openStaffMember(
  BuildContext context,
  MediaStaffMember person,
  int mediaId,
) => _openStaff(context, person.id, person.name, person.imageUrl, mediaId);

Future<void> openVoice(BuildContext context, MediaVoice voice, int mediaId) =>
    _openStaff(context, voice.id, voice.name, voice.imageUrl, mediaId);

Future<void> _openStaff(
  BuildContext context,
  int id,
  String name,
  String? imageUrl,
  int mediaId,
) => AppRoutes.staff(
  context,
  UserStaffFavourite(id: id, name: name, imageUrl: imageUrl),
  fromMediaId: mediaId,
);
