import 'package:anix/data/services/anilist_graphql_service.dart';
import 'package:anix/domain/utils/json_reading.dart';

/// What the viewer just favourited or stopped favouriting. For some seconds
/// after a change AniList may still answer with how it was before, an answer
/// the app would then keep for minutes.
class FavouriteEdits {
  FavouriteEdits(this._graphql, {this._now = DateTime.now});

  final AniListGraphqlService _graphql;
  final DateTime Function() _now;
  final Map<(int, String, int), ({bool favourite, DateTime at})> _edits = {};

  /// Longer than the details stay cached.
  static const Duration _shownFor = Duration(minutes: 11);

  /// Past this AniList knows better: it may have changed on the site.
  static const Duration _trustedFor = Duration(minutes: 1);

  (int, String, int) _key(String kind, int id) => (_graphql.session, kind, id);

  void add(String kind, int id, {required bool favourite}) =>
      _edits[_key(kind, id)] = (favourite: favourite, at: _now());

  bool? _within(Duration time, String kind, int id) {
    final edit = _edits[_key(kind, id)];
    if (edit == null || _now().difference(edit.at) > time) return null;
    return edit.favourite;
  }

  /// How it stands, when changed too recently to ask AniList.
  bool? justSet(String kind, int id) => _within(_trustedFor, kind, id);

  /// [json], the details of that [kind], with the viewer's change in it.
  Map<String, dynamic> applyTo(Map<String, dynamic> json, String kind, int id) {
    final favourite = _within(_shownFor, kind, id);
    if (favourite == null || favourite == json.flag('isFavourite')) return json;
    return {...json, 'isFavourite': favourite};
  }
}
