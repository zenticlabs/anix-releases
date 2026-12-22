import 'dart:convert';
import 'dart:io' show GZipCodec;
import 'dart:typed_data';

import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:xml/xml.dart';

/// Pure parsing for MyAnimeList imports (no I/O): usernames and URLs, the
/// XML export, the public list's JSON, and favorites from Jikan or HTML.
abstract final class MalParsing {
  static final RegExp _usernamePattern = RegExp(r'^[A-Za-z0-9_-]{2,16}$');
  static final RegExp _malUrlPattern = RegExp(
    r'myanimelist\.net/(?:profile|animelist|mangalist)/([^/?#]+)',
    caseSensitive: false,
  );

  static String? extractUsername(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    var candidate = trimmed;
    final urlMatch = _malUrlPattern.firstMatch(trimmed);
    if (urlMatch != null) {
      candidate = Uri.decodeComponent(urlMatch.group(1) ?? '');
    } else if (candidate.startsWith('@')) {
      candidate = candidate.substring(1);
    }

    candidate = candidate.trim();
    if (!_usernamePattern.hasMatch(candidate)) {
      return null;
    }
    return candidate;
  }

  static String flipMalName(String raw) {
    final trimmed = raw.trim();
    final commaIndex = trimmed.indexOf(',');
    if (commaIndex <= 0) return trimmed;
    final last = trimmed.substring(0, commaIndex).trim();
    final first = trimmed.substring(commaIndex + 1).trim();
    if (first.isEmpty || last.isEmpty) return trimmed;
    return '$first $last';
  }

  static MalFuzzyDate? parseIsoDate(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    final parts = text.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]) ?? 0;
    if (year <= 0) return null;
    final month = int.tryParse(parts[1]) ?? 0;
    final day = int.tryParse(parts[2]) ?? 0;
    return MalFuzzyDate(
      year: year,
      month: month > 0 && month <= 12 ? month : null,
      day: day > 0 && day <= 31 ? day : null,
    );
  }

  static MalFuzzyDate? parseMalLoadJsonDate(String? raw, {int? currentYear}) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;

    if (RegExp(r'^\d{4}-\d{1,2}-\d{1,2}$').hasMatch(text)) {
      return parseIsoDate(text);
    }

    final parts = text.split('-');
    if (parts.length != 3) return null;
    final month = int.tryParse(parts[0]) ?? 0;
    final day = int.tryParse(parts[1]) ?? 0;
    final yy = int.tryParse(parts[2]);
    if (yy == null) return null;

    final refYear = currentYear ?? DateTime.now().year;
    final pivot = (refYear % 100) + 1;
    final year = yy >= 100 ? yy : (yy <= pivot ? 2000 + yy : 1900 + yy);
    if (year <= 0) return null;

    return MalFuzzyDate(
      year: year,
      month: month > 0 && month <= 12 ? month : null,
      day: day > 0 && day <= 31 ? day : null,
    );
  }

  static MalFuzzyDate? fromUnixTimestamp(dynamic raw) {
    final seconds = raw is num
        ? raw.toInt()
        : int.tryParse(raw?.toString().trim() ?? '');
    if (seconds == null || seconds <= 0) return null;
    final dt = DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
    return MalFuzzyDate(year: dt.year, month: dt.month, day: dt.day);
  }

  static MalXmlParseResult parseXmlBytes(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const MalImportException(MalImportErrorCode.emptyXml);
    }

    List<int> decodedBytes = bytes;
    if (bytes.length >= 2 && bytes[0] == 0x1f && bytes[1] == 0x8b) {
      try {
        decodedBytes = GZipCodec().decode(bytes);
      } catch (_) {
        throw const MalImportException(MalImportErrorCode.gzipFailed);
      }
    }

    final xmlString = utf8.decode(decodedBytes, allowMalformed: true).trim();
    if (xmlString.isEmpty) {
      throw const MalImportException(MalImportErrorCode.emptyXml);
    }

    final XmlDocument document;
    try {
      document = XmlDocument.parse(xmlString);
    } on XmlException {
      throw const MalImportException(MalImportErrorCode.invalidXml);
    }

    final root = document.rootElement;
    if (root.name.local != 'myanimelist') {
      throw const MalImportException(MalImportErrorCode.unrecognizedXml);
    }

    String? childText(XmlElement parent, String tagName) {
      for (final child in parent.children) {
        if (child is XmlElement && child.name.local == tagName) {
          return child.innerText.trim();
        }
      }
      return null;
    }

    int childInt(XmlElement parent, String tagName) {
      return int.tryParse(childText(parent, tagName) ?? '') ?? 0;
    }

    bool childBool(XmlElement parent, String tagName) {
      final value = (childText(parent, tagName) ?? '').toLowerCase();
      return value == '1' || value == 'true' || value == 'yes';
    }

    final myInfo = root.findElements('myinfo').firstOrNull;
    final sourceUsername = myInfo != null
        ? childText(myInfo, 'user_name')
        : null;

    final animeMap = <int, MalListEntry>{};
    for (final el in root.findElements('anime')) {
      final malId = childInt(el, 'series_animedb_id');
      if (malId <= 0) continue;

      final titleRaw = childText(el, 'series_title') ?? '';
      final title = titleRaw.isNotEmpty ? titleRaw : 'Anime #$malId';
      final progress = childInt(el, 'my_watched_episodes');
      final score = childInt(el, 'my_score').clamp(0, 10);
      final isRepeating = childBool(el, 'my_rewatching');
      final status = isRepeating
          ? MediaListStatus.repeating
          : mapXmlStatus(childText(el, 'my_status'));
      final repeat = childInt(el, 'my_times_watched');
      final comments = childText(el, 'my_comments');

      animeMap[malId] = MalListEntry(
        malId: malId,
        type: MediaType.anime,
        title: title,
        status: status,
        progress: progress < 0 ? 0 : progress,
        score: score,
        repeat: repeat < 0 ? 0 : repeat,
        notes: comments != null && comments.isNotEmpty ? comments : null,
        startedAt: parseIsoDate(childText(el, 'my_start_date')),
        completedAt: parseIsoDate(childText(el, 'my_finish_date')),
      );
    }

    final mangaMap = <int, MalListEntry>{};
    for (final el in root.findElements('manga')) {
      final malId = childInt(el, 'manga_mangadb_id');
      if (malId <= 0) continue;

      final titleRaw = childText(el, 'manga_title') ?? '';
      final title = titleRaw.isNotEmpty ? titleRaw : 'MAL #$malId';
      final progress = childInt(el, 'my_read_chapters');
      final volumes = childInt(el, 'my_read_volumes');
      final score = childInt(el, 'my_score').clamp(0, 10);
      // Official MAL XML export uses `<my_rereadingg>` (double 'g').
      final isRepeating =
          childBool(el, 'my_rereadingg') || childBool(el, 'my_rereading');
      final status = isRepeating
          ? MediaListStatus.repeating
          : mapXmlStatus(childText(el, 'my_status'));
      final repeat = childInt(el, 'my_times_read');
      final comments = childText(el, 'my_comments');

      mangaMap[malId] = MalListEntry(
        malId: malId,
        type: MediaType.manga,
        title: title,
        status: status,
        progress: progress < 0 ? 0 : progress,
        progressVolumes: volumes > 0 ? volumes : null,
        score: score,
        repeat: repeat < 0 ? 0 : repeat,
        notes: comments != null && comments.isNotEmpty ? comments : null,
        startedAt: parseIsoDate(childText(el, 'my_start_date')),
        completedAt: parseIsoDate(childText(el, 'my_finish_date')),
      );
    }

    if (animeMap.isEmpty && mangaMap.isEmpty) {
      throw const MalImportException(MalImportErrorCode.noXmlEntries);
    }

    return MalXmlParseResult(
      animeEntries: animeMap.values.toList(growable: false),
      mangaEntries: mangaMap.values.toList(growable: false),
      sourceUsername: sourceUsername != null && sourceUsername.isNotEmpty
          ? sourceUsername
          : null,
    );
  }

  static MediaListStatus mapXmlStatus(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'watching':
      case 'reading':
      case 'current':
        return MediaListStatus.current;
      case 'completed':
        return MediaListStatus.completed;
      case 'on-hold':
      case 'on hold':
      case 'paused':
        return MediaListStatus.paused;
      case 'dropped':
        return MediaListStatus.dropped;
      case 'plan to watch':
      case 'plan to read':
      case 'planning':
        return MediaListStatus.planning;
      default:
        return MediaListStatus.current;
    }
  }

  static MediaListStatus mapMalStatusCode(int code) {
    switch (code) {
      case 1:
        return MediaListStatus.current;
      case 2:
        return MediaListStatus.completed;
      case 3:
        return MediaListStatus.paused;
      case 4:
        return MediaListStatus.dropped;
      case 6:
        return MediaListStatus.planning;
      default:
        return MediaListStatus.current;
    }
  }

  static int asInt(dynamic value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? fallback;
  }

  static String? asTrimmedString(dynamic value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static List<MalFavoriteItem> parseJikanFavoritesJson(
    Map<String, dynamic> data,
  ) {
    final items = <MalFavoriteItem>[];

    void addCategory(String key, MalFavoriteCategory category) {
      final rawList = data[key];
      if (rawList is! List) return;
      for (final item in rawList.whereType<Map<String, dynamic>>()) {
        final malId = asInt(item['mal_id']);
        final name =
            asTrimmedString(item['title']) ??
            asTrimmedString(item['name']) ??
            '';
        if (malId <= 0 || name.isEmpty) continue;

        String? imageUrl;
        final images = item['images'];
        if (images is Map<String, dynamic>) {
          final jpg = images['jpg'];
          final webp = images['webp'];
          if (jpg is Map<String, dynamic>) {
            imageUrl = asTrimmedString(jpg['image_url']);
          } else if (webp is Map<String, dynamic>) {
            imageUrl = asTrimmedString(webp['image_url']);
          }
        }

        items.add(
          MalFavoriteItem(
            category: category,
            malId: malId,
            name: name,
            imageUrl: imageUrl,
          ),
        );
      }
    }

    addCategory('anime', MalFavoriteCategory.anime);
    addCategory('manga', MalFavoriteCategory.manga);
    addCategory('characters', MalFavoriteCategory.character);
    addCategory('people', MalFavoriteCategory.staff);
    return items;
  }

  static List<MalFavoriteItem> parseFavoritesHtml(String html) {
    const sectionSpecs =
        <({String id, MalFavoriteCategory category, String hrefPrefix})>[
          (
            id: 'anime_favorites',
            category: MalFavoriteCategory.anime,
            hrefPrefix: 'anime',
          ),
          (
            id: 'manga_favorites',
            category: MalFavoriteCategory.manga,
            hrefPrefix: 'manga',
          ),
          (
            id: 'character_favorites',
            category: MalFavoriteCategory.character,
            hrefPrefix: 'character',
          ),
          (
            id: 'person_favorites',
            category: MalFavoriteCategory.staff,
            hrefPrefix: 'people',
          ),
          (
            id: 'company_favorites',
            category: MalFavoriteCategory.studio,
            hrefPrefix: 'anime/producer',
          ),
        ];

    final allMarkers =
        sectionSpecs
            .map(
              (spec) => (
                spec: spec,
                match: RegExp(
                  'id=["\']${RegExp.escape(spec.id)}["\']',
                  caseSensitive: false,
                ).firstMatch(html),
              ),
            )
            .where((entry) => entry.match != null)
            .toList()
          ..sort((a, b) => a.match!.start.compareTo(b.match!.start));

    final items = <MalFavoriteItem>[];
    final seen = <String>{};

    for (var i = 0; i < allMarkers.length; i++) {
      final start = allMarkers[i].match!.start;
      final end = i + 1 < allMarkers.length
          ? allMarkers[i + 1].match!.start
          : html.length;
      final sectionHtml = html.substring(start, end);
      final spec = allMarkers[i].spec;

      final liRegex = RegExp(
        r'<li[^>]*class=["\x27][^"\x27]*btn-fav[^"\x27]*["\x27]([^>]*)>([\s\S]*?)</li>',
        caseSensitive: false,
      );

      for (final liMatch in liRegex.allMatches(sectionHtml)) {
        final liAttrs = liMatch.group(1) ?? '';
        final liBody = liMatch.group(2) ?? '';

        final hrefRegex = RegExp(
          'href=["\'](?:https?://[^/]+)?/${RegExp.escape(spec.hrefPrefix)}/(\\d+)',
          caseSensitive: false,
        );
        final hrefMatch = hrefRegex.firstMatch(liBody);
        if (hrefMatch == null) continue;
        final malId = int.tryParse(hrefMatch.group(1) ?? '') ?? 0;
        if (malId <= 0) continue;

        final titleSpanMatch = RegExp(
          r'<span[^>]*class=["\x27][^"\x27]*\btitle\b[^"\x27]*["\x27][^>]*>([\s\S]*?)</span>',
          caseSensitive: false,
        ).firstMatch(liBody);
        final liTitleAttrMatch = RegExp(
          r'title=["\x27]([^"\x27]+)["\x27]',
          caseSensitive: false,
        ).firstMatch(liAttrs);

        final rawName = titleSpanMatch != null
            ? stripTags(titleSpanMatch.group(1) ?? '')
            : (liTitleAttrMatch?.group(1) ?? '');
        final name = unescapeHtml(rawName).trim();
        if (name.isEmpty) continue;

        final key = '${spec.category.name}:$malId';
        if (!seen.add(key)) continue;

        final usersSpanMatch = RegExp(
          r'<span[^>]*class=["\x27][^"\x27]*\busers\b[^"\x27]*["\x27][^>]*>([\s\S]*?)</span>',
          caseSensitive: false,
        ).firstMatch(liBody);
        final subtitle = usersSpanMatch != null
            ? unescapeHtml(stripTags(usersSpanMatch.group(1) ?? '')).trim()
            : null;

        String? imageUrl;
        final imgTagMatch = RegExp(
          r'<img([^>]+)>',
          caseSensitive: false,
        ).firstMatch(liBody);
        if (imgTagMatch != null) {
          final imgAttrs = imgTagMatch.group(1) ?? '';
          final dataSrc = RegExp(
            r'data-src=["\x27]([^"\x27]+)["\x27]',
            caseSensitive: false,
          ).firstMatch(imgAttrs)?.group(1);
          final src = RegExp(
            r'\bsrc=["\x27]([^"\x27]+)["\x27]',
            caseSensitive: false,
          ).firstMatch(imgAttrs)?.group(1);
          for (final candidate in [dataSrc, src]) {
            if (candidate != null &&
                candidate.trim().isNotEmpty &&
                !candidate.contains('spacer.gif')) {
              imageUrl = candidate.trim();
              break;
            }
          }
        }

        items.add(
          MalFavoriteItem(
            category: spec.category,
            malId: malId,
            name: name,
            subtitle: subtitle != null && subtitle.isNotEmpty ? subtitle : null,
            imageUrl: imageUrl,
          ),
        );
      }
    }

    return items;
  }

  static String stripTags(String raw) =>
      raw.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ');

  static String unescapeHtml(String input) {
    return input
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&nbsp;', ' ')
        .replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (m) {
          final code = int.tryParse(m.group(1) ?? '', radix: 16);
          return code != null ? String.fromCharCode(code) : m.group(0)!;
        })
        .replaceAllMapped(RegExp(r'&#(\d+);'), (m) {
          final code = int.tryParse(m.group(1) ?? '');
          return code != null ? String.fromCharCode(code) : m.group(0)!;
        });
  }
}
