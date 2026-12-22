/// Leaves adult (18+) titles out of AniList answers.
library;

/// Where a list item of an AniList answer keeps the title it is about: an
/// activity, schedule or list entry, a relation edge, a recommendation.
const _titleFields = ['media', 'node', 'mediaRecommendation'];

/// [data], an AniList answer, without the list items that are an adult title
/// or are about one, at any depth. Only lists lose items: the title a detail
/// screen asked for stays. Queries must select `isAdult` for it to be seen.
Map<String, dynamic> withoutAdultTitles(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value) in data.entries) key: _pruned(value),
};

Object? _pruned(Object? json) => switch (json) {
  final Map<String, dynamic> map => withoutAdultTitles(map),
  final List<dynamic> list => [
    for (final item in list)
      if (!_isAdultItem(item)) _pruned(item),
  ],
  _ => json,
};

bool _isAdultItem(Object? item) =>
    item is Map<String, dynamic> &&
    (_isAdult(item) || _titleFields.any((field) => _isAdult(item[field])));

bool _isAdult(Object? title) =>
    title is Map<String, dynamic> && title['isAdult'] == true;

/// [data] with the pictures, trailer and synopsis of its adult titles
/// removed, at any depth.
Map<String, dynamic> withoutAdultArt(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value) in data.entries)
    if (!_isAdult(data) || !_artFields.contains(key)) key: _artless(value),
};

const _artFields = {'coverImage', 'bannerImage', 'trailer', 'description'};

Object? _artless(Object? json) => switch (json) {
  final Map<String, dynamic> map => withoutAdultArt(map),
  final List<dynamic> list => [for (final item in list) _artless(item)],
  _ => json,
};
