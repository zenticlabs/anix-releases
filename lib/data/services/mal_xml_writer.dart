import 'dart:convert';
import 'dart:typed_data';

import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:xml/xml.dart';

/// Writes MAL list entries as a MyAnimeList export XML, the format AniList's
/// own importer (anilist.co/settings/import) reads. AniList imports such a
/// file on its servers, without the app's per-minute API limit.
abstract final class MalXmlWriter {
  /// One file per media type, like MAL's own export. Entries of the other
  /// type are ignored.
  static String build({
    required String username,
    required MediaType type,
    required List<MalListEntry> entries,
    bool useFallbackDates = true,
  }) {
    final isAnime = type == MediaType.anime;
    final typed = entries.where((e) => e.type == type).toList(growable: false);

    int countOf(MediaListStatus status) =>
        typed.where((e) => _baseStatus(e.status) == status).length;

    final builder = XmlBuilder();
    builder.processing('xml', 'version="1.0" encoding="UTF-8"');
    builder.element(
      'myanimelist',
      nest: () {
        builder.element(
          'myinfo',
          nest: () {
            _text(builder, 'user_id', '0');
            _text(builder, 'user_name', username);
            _text(builder, 'user_export_type', isAnime ? '1' : '2');
            _text(
              builder,
              isAnime ? 'user_total_anime' : 'user_total_manga',
              '${typed.length}',
            );
            _text(
              builder,
              isAnime ? 'user_total_watching' : 'user_total_reading',
              '${countOf(MediaListStatus.current)}',
            );
            _text(
              builder,
              'user_total_completed',
              '${countOf(MediaListStatus.completed)}',
            );
            _text(
              builder,
              'user_total_onhold',
              '${countOf(MediaListStatus.paused)}',
            );
            _text(
              builder,
              'user_total_dropped',
              '${countOf(MediaListStatus.dropped)}',
            );
            _text(
              builder,
              isAnime ? 'user_total_plantowatch' : 'user_total_plantoread',
              '${countOf(MediaListStatus.planning)}',
            );
          },
        );
        for (final entry in typed) {
          if (isAnime) {
            _writeAnime(builder, entry, useFallbackDates);
          } else {
            _writeManga(builder, entry, useFallbackDates);
          }
        }
      },
    );
    return '${builder.buildDocument().toXmlString(pretty: true)}\n';
  }

  /// [build] as UTF-8 bytes, ready to save to a file.
  static Uint8List buildBytes({
    required String username,
    required MediaType type,
    required List<MalListEntry> entries,
    bool useFallbackDates = true,
  }) => Uint8List.fromList(
    utf8.encode(
      build(
        username: username,
        type: type,
        entries: entries,
        useFallbackDates: useFallbackDates,
      ),
    ),
  );

  /// File name in MAL's style, e.g. `animelist_user.xml`.
  static String fileName(String username, MediaType type) {
    final safeUser = username.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final prefix = type == MediaType.anime ? 'animelist' : 'mangalist';
    return safeUser.isEmpty ? '$prefix.xml' : '${prefix}_$safeUser.xml';
  }

  static void _writeAnime(
    XmlBuilder builder,
    MalListEntry entry,
    bool useFallbackDates,
  ) {
    builder.element(
      'anime',
      nest: () {
        _text(builder, 'series_animedb_id', '${entry.malId}');
        _cdata(builder, 'series_title', entry.title);
        _text(builder, 'my_id', '0');
        _text(
          builder,
          'my_watched_episodes',
          '${_nonNegative(entry.progress)}',
        );
        _writeCommon(builder, entry, useFallbackDates);
        _text(builder, 'my_times_watched', '${_nonNegative(entry.repeat)}');
        _text(builder, 'my_rewatching', _repeatingFlag(entry));
        _text(builder, 'update_on_import', '1');
      },
    );
  }

  static void _writeManga(
    XmlBuilder builder,
    MalListEntry entry,
    bool useFallbackDates,
  ) {
    builder.element(
      'manga',
      nest: () {
        _text(builder, 'manga_mangadb_id', '${entry.malId}');
        _cdata(builder, 'manga_title', entry.title);
        _text(builder, 'my_id', '0');
        _text(
          builder,
          'my_read_volumes',
          '${_nonNegative(entry.progressVolumes ?? 0)}',
        );
        _text(builder, 'my_read_chapters', '${_nonNegative(entry.progress)}');
        _writeCommon(builder, entry, useFallbackDates);
        _text(builder, 'my_times_read', '${_nonNegative(entry.repeat)}');
        _text(builder, 'my_rereading', _repeatingFlag(entry));
        _text(builder, 'update_on_import', '1');
      },
    );
  }

  static void _writeCommon(
    XmlBuilder builder,
    MalListEntry entry,
    bool useFallbackDates,
  ) {
    _text(
      builder,
      'my_start_date',
      _date(entry.effectiveStartedAt(useFallbackDates)),
    );
    _text(
      builder,
      'my_finish_date',
      _date(entry.effectiveCompletedAt(useFallbackDates)),
    );
    _text(builder, 'my_score', '${entry.score.clamp(0, 10)}');
    _text(builder, 'my_status', _statusLabel(entry));
    _cdata(builder, 'my_comments', entry.notes?.trim() ?? '');
  }

  /// MAL has no "repeating" status: a rewatch is "Watching" plus a flag.
  static MediaListStatus _baseStatus(MediaListStatus status) =>
      status == MediaListStatus.repeating ? MediaListStatus.current : status;

  static String _repeatingFlag(MalListEntry entry) =>
      entry.status == MediaListStatus.repeating ? '1' : '0';

  static String _statusLabel(MalListEntry entry) {
    final isAnime = entry.type == MediaType.anime;
    return switch (_baseStatus(entry.status)) {
      MediaListStatus.current => isAnime ? 'Watching' : 'Reading',
      MediaListStatus.completed => 'Completed',
      MediaListStatus.paused => 'On-Hold',
      MediaListStatus.dropped => 'Dropped',
      MediaListStatus.planning ||
      MediaListStatus.repeating => isAnime ? 'Plan to Watch' : 'Plan to Read',
    };
  }

  /// `YYYY-MM-DD`, with zeros for unknown parts (MAL's `0000-00-00`).
  static String _date(MalFuzzyDate? date) {
    if (date == null || !date.isValid) return '0000-00-00';
    String pad(int? value, int width) =>
        (value != null && value > 0 ? value : 0).toString().padLeft(width, '0');
    return '${pad(date.year, 4)}-${pad(date.month, 2)}-${pad(date.day, 2)}';
  }

  static int _nonNegative(int value) => value < 0 ? 0 : value;

  static void _text(XmlBuilder builder, String name, String value) {
    builder.element(name, nest: () => builder.text(_clean(value)));
  }

  static void _cdata(XmlBuilder builder, String name, String value) {
    builder.element(name, nest: () => builder.cdata(_clean(value)));
  }

  static final RegExp _forbidden = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  /// Drops characters XML 1.0 forbids and splits `]]>` so CDATA stays valid.
  static String _clean(String value) =>
      value.replaceAll(_forbidden, '').replaceAll(']]>', ']] >');
}
