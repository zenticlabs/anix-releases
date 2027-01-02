import 'dart:convert';
import 'dart:io';

import 'package:anix/data/services/mal_import_service.dart';
import 'package:anix/data/services/mal_parsing.dart';
import 'package:anix/domain/models/mal_import_exception.dart';
import 'package:anix/domain/models/mal_import_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('extracts plain, @-prefixed, and MAL URLs cleanly', () {
    expect(MalParsing.extractUsername('Xinil'), 'Xinil');
    expect(MalParsing.extractUsername('  @anime_fan  '), 'anime_fan');
    expect(
      MalParsing.extractUsername('https://myanimelist.net/profile/User_123'),
      'User_123',
    );
    expect(
      MalParsing.extractUsername(
        'https://myanimelist.net/animelist/User-99?status=2',
      ),
      'User-99',
    );
    expect(
      MalParsing.extractUsername('https://myanimelist.net/mangalist/Akira'),
      'Akira',
    );
    expect(MalParsing.extractUsername('a'), isNull);
    expect(MalParsing.extractUsername('bad user!'), isNull);
  });

  test(
    'parses anime & manga XML with CDATA, partial dates, repeating & typo',
    () {
      const xml = '''<?xml version="1.0" encoding="UTF-8" ?>
    <myanimelist>
      <myinfo>
        <user_name>haruo_mal</user_name>
      </myinfo>
      <anime>
        <series_animedb_id>1</series_animedb_id>
        <series_title><![CDATA[Cowboy Bebop]]></series_title>
        <my_watched_episodes>26</my_watched_episodes>
        <my_start_date>2020-00-00</my_start_date>
        <my_finish_date>2021-05-14</my_finish_date>
        <my_score>10</my_score>
        <my_status>Completed</my_status>
        <my_rewatching>1</my_rewatching>
        <my_times_watched>2</my_times_watched>
        <my_comments><![CDATA[Classic]]></my_comments>
      </anime>
      <manga>
        <manga_mangadb_id>2</manga_mangadb_id>
        <manga_title><![CDATA[Berserk]]></manga_title>
        <my_read_chapters>364</my_read_chapters>
        <my_read_volumes>41</my_read_volumes>
        <my_start_date>0000-00-00</my_start_date>
        <my_finish_date>0000-00-00</my_finish_date>
        <my_score>9</my_score>
        <my_status>Reading</my_status>
        <my_rereadingg>1</my_rereadingg>
        <my_times_read>1</my_times_read>
      </manga>
    </myanimelist>''';

      final bytes = Uint8List.fromList(utf8.encode(xml));
      final parsed = MalParsing.parseXmlBytes(bytes);

      expect(parsed.sourceUsername, 'haruo_mal');
      expect(parsed.animeEntries, hasLength(1));
      expect(parsed.mangaEntries, hasLength(1));

      final anime = parsed.animeEntries.first;
      expect(anime.malId, 1);
      expect(anime.title, 'Cowboy Bebop');
      expect(anime.status, MediaListStatus.repeating);
      expect(anime.progress, 26);
      expect(anime.score, 10);
      expect(anime.repeat, 2);
      expect(anime.notes, 'Classic');
      expect(anime.startedAt, const MalFuzzyDate(year: 2020));
      expect(
        anime.completedAt,
        const MalFuzzyDate(year: 2021, month: 5, day: 14),
      );

      final manga = parsed.mangaEntries.first;
      expect(manga.malId, 2);
      expect(manga.type, MediaType.manga);
      expect(manga.status, MediaListStatus.repeating);
      expect(manga.progress, 364);
      expect(manga.progressVolumes, 41);
      expect(manga.startedAt, isNull);
    },
  );

  test('parses gzipped .xml.gz payload and rejects invalid XML', () {
    const xml = '''<myanimelist>
      <anime>
        <series_animedb_id>5114</series_animedb_id>
        <series_title>Fullmetal Alchemist: Brotherhood</series_title>
        <my_watched_episodes>64</my_watched_episodes>
        <my_score>10</my_score>
        <my_status>Completed</my_status>
      </anime>
    </myanimelist>''';

    final gzBytes = Uint8List.fromList(GZipCodec().encode(utf8.encode(xml)));
    final parsed = MalParsing.parseXmlBytes(gzBytes);
    expect(parsed.totalCount, 1);
    expect(parsed.animeEntries.first.malId, 5114);

    expect(
      () => MalParsing.parseXmlBytes(
        Uint8List.fromList(utf8.encode('<notmal/>')),
      ),
      throwsA(isA<MalImportException>()),
    );
  });

  test(
    'paginates 300+ items, parses numeric titles, MM-DD-YY and fallback dates',
    () async {
      final page0 = List.generate(300, (i) {
        if (i == 0) {
          return {
            'anime_id': 41457,
            'anime_title': 86,
            'status': 2,
            'score': 9,
            'num_watched_episodes': 11,
            'start_date_string': '12-31-99',
            'finish_date_string': '04-12-24',
            'created_at': 1700000000,
            'updated_at': 1705000000,
            'notes': 2021,
          };
        }
        return {
          'anime_id': 1000 + i,
          'anime_title': 'Show $i',
          'status': 1,
          'score': 0,
          'num_watched_episodes': 1,
          'created_at': 1700000000,
          'updated_at': 1705000000,
        };
      });
      final page1 = [
        {
          'anime_id': 9999,
          'anime_title': 'Final Show',
          'status': 6,
          'score': 0,
          'num_watched_episodes': 0,
        },
      ];

      final client = MockClient((req) async {
        expect(req.headers['user-agent'], 'AniX/1.0');
        final offset = req.url.queryParameters['offset'];
        if (offset == '0') {
          return http.Response(jsonEncode(page0), 200);
        }
        if (offset == '300') {
          return http.Response(jsonEncode(page1), 200);
        }
        return http.Response('[]', 200);
      });

      final service = MalImportService(
        client: client,
        pageDelay: Duration.zero,
      );
      final entries = await service.fetchPublicList('Xinil', MediaType.anime);

      expect(entries, hasLength(301));
      final first = entries.first;
      expect(first.malId, 41457);
      expect(first.title, '86');
      expect(first.notes, '2021');
      expect(
        first.startedAt,
        const MalFuzzyDate(year: 1999, month: 12, day: 31),
      );
      expect(
        first.completedAt,
        const MalFuzzyDate(year: 2024, month: 4, day: 12),
      );
      expect(first.fallbackStartedAt?.year, 2023);
      expect(first.fallbackCompletedAt?.year, 2024);
    },
  );

  test('throws MalPrivateOrNotFoundException on HTTP 400', () async {
    final client = MockClient(
      (_) async =>
          http.Response('{"errors":[{"message":"invalid request"}]}', 400),
    );
    final service = MalImportService(client: client, pageDelay: Duration.zero);

    expect(
      () => service.fetchPublicList('PrivateUser', MediaType.anime),
      throwsA(isA<MalPrivateOrNotFoundException>()),
    );
  });

  test(
    'parses all 5 HTML favorite categories, unescapes entities & drops spacer.gif',
    () async {
      const html = '''
    <html><body>
      <ul id="anime_favorites">
        <li class="btn-fav" title="Steins;Gate">
          <a href="/anime/9253/Steins_Gate">
            <img data-src="https://cdn.myanimelist.net/images/anime/5/73199.jpg" src="https://cdn.myanimelist.net/images/spacer.gif" />
            <span class="title">Steins&amp;Gate</span>
          </a>
        </li>
      </ul>
      <ul id="manga_favorites">
        <li class="btn-fav">
          <a href="/manga/2/Berserk">
            <img src="https://cdn.myanimelist.net/images/spacer.gif" />
            <span class="title">Berserk</span>
          </a>
        </li>
      </ul>
      <ul id="character_favorites">
        <li class="btn-fav">
          <a href="/character/1/Spiegel_Spike">
            <span class="title">Spiegel, Spike</span>
          </a>
        </li>
      </ul>
      <ul id="person_favorites">
        <li class="btn-fav">
          <a href="/people/1/Seki_Tomokazu">
            <span class="title">Seki, Tomokazu</span>
          </a>
        </li>
      </ul>
      <ul id="company_favorites">
        <li class="btn-fav">
          <a href="/anime/producer/14/Sunrise">
            <span class="title">Sunrise</span>
          </a>
        </li>
      </ul>
    </body></html>
    ''';

      final client = MockClient((req) async {
        // Verify we do NOT send a browser Accept header on /profile requests.
        expect(req.headers.containsKey('accept'), isFalse);
        expect(req.headers['user-agent'], 'AniX/1.0');
        return http.Response(html, 200);
      });

      final service = MalImportService(
        client: client,
        pageDelay: Duration.zero,
      );
      final favs = await service.fetchPublicFavorites('Xinil');

      expect(favs, hasLength(5));
      expect(favs[0].category, MalFavoriteCategory.anime);
      expect(favs[0].name, 'Steins&Gate');
      expect(
        favs[0].imageUrl,
        'https://cdn.myanimelist.net/images/anime/5/73199.jpg',
      );
      expect(favs[1].category, MalFavoriteCategory.manga);
      expect(favs[1].imageUrl, isNull);
      expect(MalParsing.flipMalName(favs[2].name), 'Spike Spiegel');
      expect(MalParsing.flipMalName(favs[3].name), 'Tomokazu Seki');
      expect(favs[4].category, MalFavoriteCategory.studio);
    },
  );

  test('a name is unescaped once, and a code no character has stays', () {
    final favs = MalParsing.parseFavoritesHtml('''
      <ul id="anime_favorites">
        <li class="btn-fav">
          <a href="/anime/1/a"><span class="title">A &amp;lt; B</span></a>
        </li>
        <li class="btn-fav">
          <a href="/anime/2/b"><span class="title">C &#99999999;</span></a>
        </li>
      </ul>
    ''');
    expect(favs.map((f) => f.name), ['A &lt; B', 'C &#99999999;']);
  });

  test(
    'falls back cleanly to Jikan v4 when MAL HTML contains AWS WAF marker',
    () async {
      final client = MockClient((req) async {
        if (req.url.host == 'myanimelist.net') {
          return http.Response(
            '<script>window.awsWafCookieDomainList=[];</script>',
            200,
          );
        }
        expect(req.url.host, 'api.jikan.moe');
        return http.Response(
          jsonEncode({
            'data': {
              'anime': [
                {
                  'mal_id': 1,
                  'title': 'Cowboy Bebop',
                  'images': {
                    'jpg': {'image_url': 'https://cdn.jikan.moe/1.jpg'},
                  },
                },
              ],
              'characters': [
                {'mal_id': 417, 'name': 'Lamperouge, Lelouch'},
              ],
            },
          }),
          200,
        );
      });

      final service = MalImportService(
        client: client,
        pageDelay: Duration.zero,
      );
      final favs = await service.fetchPublicFavorites('Xinil');
      expect(favs, hasLength(2));
      expect(favs.first.name, 'Cowboy Bebop');
      expect(favs.last.category, MalFavoriteCategory.character);
    },
  );
}
