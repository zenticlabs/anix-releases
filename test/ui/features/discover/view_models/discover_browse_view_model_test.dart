import 'dart:async';

import 'package:anix/data/repositories/media_repository.dart';
import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/year_range.dart';
import 'package:anix/domain/utils/tag_filter.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/discover/view_models/discover_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_media_repository.dart';

void main() {
  test('a genre or a tag is a search of its own', () {
    DiscoverBrowseViewModel about(DiscoverBrowseKind kind, String name) =>
        DiscoverBrowseViewModel(
          mediaRepository: _RecordingMediaRepository(),
          kind: kind,
          type: MediaType.manga,
          name: name,
        );
    final genre = about(DiscoverBrowseKind.genre, 'Drama');
    expect(genre.filter.genres, ['Drama']);
    expect(genre.hasChangedFilters, isFalse);
    final tag = about(DiscoverBrowseKind.tag, 'Pirates');
    expect(tag.filter.tags, const TagFilter(included: {'Pirates'}));
    expect(tag.type, MediaType.manga);
    expect(tag.pickedThemes, ['Pirates']);
    tag.applyFilter(
      const DiscoverFilter(
        type: MediaType.manga,
        genres: ['Drama'],
        tags: TagFilter(included: {'Acting', 'Pirates'}, excluded: {'War'}),
      ),
    );
    expect(tag.pickedThemes, ['Pirates', 'Drama', 'Acting']);
    tag.applyFilter(const DiscoverFilter(type: MediaType.manga));
    expect(tag.pickedThemes, isEmpty);
    expect(tag.hasChangedFilters, isTrue);
    genre.dispose();
    tag.dispose();
  });

  test('loads the row by its sort and pages on', () async {
    final repo = _RecordingMediaRepository();
    final vm = DiscoverBrowseViewModel(
      mediaRepository: repo,
      kind: DiscoverBrowseKind.topRated,
      type: MediaType.manga,
    );
    await vm.load();
    expect(repo.lastSort, ['SCORE_DESC']);
    expect(repo.lastSeason, isNull);
    expect(vm.items.map((m) => m.id), [101]);

    await vm.loadMore();
    expect(repo.lastDiscoverPage, 2);
    expect(vm.items.map((m) => m.id), [101, 201]);
    vm.dispose();
  });

  test('shows the row it came from until the first page arrives', () {
    final vm = DiscoverBrowseViewModel(
      mediaRepository: _RecordingMediaRepository(),
      kind: DiscoverBrowseKind.trending,
      type: MediaType.anime,
      initialItems: const [
        Media(
          id: 7,
          type: MediaType.anime,
          title: MediaTitle(userPreferred: 'A'),
        ),
      ],
    );
    expect(vm.items.single.id, 7);
    vm.dispose();
  });

  test('season steps wrap the year and only load where they stop', () async {
    final repo = _RecordingMediaRepository();
    final vm = DiscoverBrowseViewModel(
      mediaRepository: repo,
      kind: DiscoverBrowseKind.season,
      type: MediaType.anime,
      now: DateTime(2026, 11),
    );
    expect(vm.isOneSeason, isTrue);
    vm.stepSeason(1);
    expect(vm.filter.season, MediaSeason.winter);
    expect(vm.filter.years, const YearRange.single(2027));
    vm.stepSeason(-1);
    vm.stepSeason(-1);
    expect(vm.filter.season, MediaSeason.summer);
    expect(vm.hasChangedFilters, isFalse);
    expect(repo.discoverCalls, 0);
    expect(vm.isLoading, isTrue);

    await Future<void>.delayed(
      DiscoverBrowseViewModel.seasonStepDelay +
          const Duration(milliseconds: 50),
    );
    expect(repo.discoverCalls, 1);
    expect(repo.lastSeason, MediaSeason.summer);
    expect(repo.lastSeasonYear, 2026);
    expect(repo.lastYears, isNull);
    expect(repo.lastSort, ['POPULARITY_DESC']);
    expect(vm.isLoading, isFalse);
    vm.dispose();
  });

  test(
    'typing waits, keeps one request on the wire, shows the latest',
    () async {
      final repo = _RecordingMediaRepository();
      final vm = DiscoverBrowseViewModel(
        mediaRepository: repo,
        kind: DiscoverBrowseKind.trending,
        type: MediaType.anime,
      );
      final slow = Completer<void>();
      repo.gate = slow;
      unawaited(vm.load());
      vm.setSearch('fri');
      await Future<void>.delayed(
        DiscoverBrowseViewModel.searchDelay + const Duration(milliseconds: 50),
      );
      expect(repo.discoverCalls, 1);
      repo.gate = null;
      slow.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.discoverCalls, 2);
      expect(repo.lastSearch, 'fri');
      expect(vm.isLoading, isFalse);
      vm.dispose();
    },
  );

  test('filters other than the row own light the dot; clear restores', () {
    final vm = DiscoverBrowseViewModel(
      mediaRepository: _RecordingMediaRepository(),
      kind: DiscoverBrowseKind.topRated,
      type: MediaType.anime,
    );
    expect(vm.hasChangedFilters, isFalse);
    vm.applyFilter(vm.filter.copyWith(genres: ['Drama']));
    expect(vm.hasChangedFilters, isTrue);
    vm.applyFilter(vm.initialFilter);
    expect(vm.hasChangedFilters, isFalse);
    vm.dispose();
  });

  test('a page asked by scrolling is skipped, not an error, when the quota '
      'is tight', () async {
    final repo = _RecordingMediaRepository();
    final vm = DiscoverBrowseViewModel(
      mediaRepository: repo,
      kind: DiscoverBrowseKind.trending,
      type: MediaType.anime,
    );
    await vm.load();
    repo.rateLimitOptional = true;
    await vm.loadMore(auto: true);
    expect(repo.lastOptional, isTrue);
    expect(vm.error, isNull);
    expect(vm.hasNextPage, isTrue);

    final calls = repo.discoverCalls;
    await vm.loadMore(auto: true);
    expect(repo.discoverCalls, calls);
    vm.dispose();
  });
}

class _RecordingMediaRepository extends FakeMediaRepository {
  List<String>? lastSort;
  MediaSeason? lastSeason;
  int? lastSeasonYear;
  YearRange? lastYears;
  String? lastSearch;
  bool? lastOptional;
  bool rateLimitOptional = false;
  Completer<void>? gate;

  @override
  Future<MediaPageResult> discoverMedia({
    int page = 1,
    int perPage = 20,
    MediaType type = MediaType.anime,
    String? search,
    List<String>? genres,
    List<String>? excludedGenres,
    TagFilter tags = TagFilter.none,
    List<String>? formats,
    String? status,
    MediaSeason? season,
    int? seasonYear,
    YearRange? years,
    List<String> sort = const ['TRENDING_DESC', 'POPULARITY_DESC'],
    bool forceRefresh = false,
    bool optional = false,
  }) async {
    lastSort = sort;
    lastSeason = season;
    lastSeasonYear = seasonYear;
    lastYears = years;
    lastSearch = search;
    lastOptional = optional;
    if (optional && rateLimitOptional) {
      discoverCalls++;
      throw const AniListException(AniListErrorCode.rateLimited);
    }
    final wait = gate;
    final result = super.discoverMedia(page: page, type: type);
    if (wait != null) await wait.future;
    return result;
  }
}
