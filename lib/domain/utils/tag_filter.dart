/// Tags a list or a search is narrowed to: a title must have every one of
/// [included] and none of [excluded].
class TagFilter {
  const TagFilter({this.included = const {}, this.excluded = const {}});

  static const none = TagFilter();

  final Set<String> included;
  final Set<String> excluded;

  int get count => included.length + excluded.length;

  bool get isActive => included.isNotEmpty || excluded.isNotEmpty;

  bool matches(Set<String> tags) =>
      tags.containsAll(included) && !excluded.any(tags.contains);

  /// Without [tag], wanted or left out.
  TagFilter without(String tag) => TagFilter(
    included: {...included}..remove(tag),
    excluded: {...excluded}..remove(tag),
  );

  static bool _same(Set<String> a, Set<String> b) =>
      a.length == b.length && a.containsAll(b);

  @override
  bool operator ==(Object other) =>
      other is TagFilter &&
      _same(included, other.included) &&
      _same(excluded, other.excluded);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(included),
    Object.hashAllUnordered(excluded),
  );
}
