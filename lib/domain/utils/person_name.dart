/// A character's or staff member's name from AniList's `name { full
/// userPreferred }`: the form the account prefers, else the full one; ''
/// when neither is there.
String preferredName(Object? name) {
  if (name is! Map<String, dynamic>) return '';
  for (final key in const ['userPreferred', 'full']) {
    final value = name[key];
    if (value is String && value.trim().isNotEmpty) return value.trim();
  }
  return '';
}
