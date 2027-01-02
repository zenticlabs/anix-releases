/// The categories of AniList's forum, in the order the tabs show them: what
/// people come for first. The API has no way to ask for them.
enum ForumCategory {
  releases(5),
  news(8),
  recommendations(15),
  forumGames(16),
  events(19),
  anime(1),
  manga(2),
  general(7),
  lightNovels(3),
  visualNovels(4),
  gaming(10),
  music(9),
  apps(18),
  listCustomisation(14),
  siteFeedback(11),
  bugReports(12),
  announcements(13);

  const ForumCategory(this.id);

  final int id;

  /// Null for one the app doesn't know.
  static ForumCategory? fromId(int id) =>
      values.where((category) => category.id == id).firstOrNull;
}
