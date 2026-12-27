import 'dart:math';

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/utils/cover_top.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_media_repository.dart';
import '../../../../helpers/trending_media_repository.dart';

List<int> _ids(OnboardingViewModel vm, OnboardingTopic topic) => [
  for (var round = 0; round < 12; round++) vm.titleFor(topic, round)!.id,
];

Future<OnboardingViewModel> _load({
  int seed = 1,
  Future<CoverTop?> Function(String url) readCoverTop = calmCoverTop,
}) async {
  final vm = OnboardingViewModel(
    mediaRepository: TrendingMediaRepository(),
    readCoverTop: readCoverTop,
    random: Random(seed),
  );
  addTearDown(vm.dispose);
  await vm.loadTitles();
  return vm;
}

void main() {
  test(
    'gives each topic its own titles, the airing ones to episodes',
    () async {
      final vm = await _load();
      final track = _ids(vm, OnboardingTopic.track).toSet();
      final episodes = _ids(vm, OnboardingTopic.newEpisodes).toSet();
      final compare = _ids(vm, OnboardingTopic.compare).toSet();

      // Two are airing; a third anime keeps the slide from repeating itself.
      expect(episodes, containsAll(<int>[1, 2]));
      expect(episodes, hasLength(3));
      expect(track.union(compare), hasLength(2));
      expect(track.union(compare).intersection(episodes), isEmpty);
      expect(track.intersection(compare), isEmpty);
    },
  );

  test('leaves out what has no cover or is not out yet', () async {
    final vm = await _load();
    final all = [
      for (final topic in OnboardingTopic.values) ..._ids(vm, topic),
    ];
    expect(all, isNot(contains(6)));
    expect(all, isNot(contains(7)));
  });

  test('draws another order when it opens again', () async {
    final orders = {
      for (var seed = 0; seed < 8; seed++)
        _ids(await _load(seed: seed), OnboardingTopic.track).join(','),
    };
    expect(orders.length, greaterThan(1));
  });

  test('has no titles when they fail to load', () async {
    final vm = OnboardingViewModel(
      mediaRepository: FakeMediaRepository()..failNextDiscover = true,
      readCoverTop: calmCoverTop,
    );
    addTearDown(vm.dispose);
    await vm.loadTitles();
    expect(vm.titleFor(OnboardingTopic.track, 0), isNull);
  });

  test('still fills every topic without airing titles', () async {
    final vm = OnboardingViewModel(
      mediaRepository: TrendingMediaRepository(airs: false),
      readCoverTop: calmCoverTop,
    );
    addTearDown(vm.dispose);
    await vm.loadTitles();
    for (final topic in OnboardingTopic.values) {
      expect(vm.titleFor(topic, 0), isA<Media>());
    }
  });

  test('leaves out covers that could not be read', () async {
    final vm = await _load(
      readCoverTop: (url) async =>
          url.contains('/3.') ? null : const CoverTop(detail: 2, light: 1),
    );
    final all = {
      for (final topic in OnboardingTopic.values) ..._ids(vm, topic),
    };
    expect(all, {1, 2, 4, 5});
    expect(vm.shadeFor(vm.titleFor(OnboardingTopic.track, 0)), 0.3);
  });

  test('prefers calm covers when there are enough', () async {
    final vm = OnboardingViewModel(
      mediaRepository: TrendingMediaRepository(extra: 10),
      readCoverTop: (url) async =>
          CoverTop(detail: url.contains('/1.') ? 40 : 2, light: 0),
    );
    addTearDown(vm.dispose);
    await vm.loadTitles();
    final all = {
      for (final topic in OnboardingTopic.values) ..._ids(vm, topic),
    };
    expect(all, isNot(contains(1)));
  });

  test('shows titles even if no cover could be read', () async {
    final vm = await _load(readCoverTop: (_) async => null);
    expect(vm.titleFor(OnboardingTopic.track, 0), isNotNull);
    expect(vm.shadeFor(vm.titleFor(OnboardingTopic.track, 0)), 0);
  });

  test('compares only on titles with two characters to show', () async {
    for (var seed = 0; seed < 8; seed++) {
      final vm = OnboardingViewModel(
        mediaRepository: TrendingMediaRepository(faceless: 3),
        readCoverTop: calmCoverTop,
        random: Random(seed),
      );
      addTearDown(vm.dispose);
      await vm.loadTitles();
      expect(_ids(vm, OnboardingTopic.compare), isNot(contains(3)));
      final media = vm.titleFor(OnboardingTopic.compare, 0)!;
      expect(vm.facesOf(media), hasLength(2));
    }
  });

  test('shares the titles out when nearly all of them are airing', () async {
    final vm = OnboardingViewModel(
      mediaRepository: TrendingMediaRepository(extra: 10, allAir: true),
      readCoverTop: calmCoverTop,
    );
    addTearDown(vm.dispose);
    await vm.loadTitles();
    final shown = [
      for (final topic in OnboardingTopic.values) _ids(vm, topic).toSet(),
    ];
    expect(shown.map((ids) => ids.length), everyElement(5));
    expect(shown.expand((ids) => ids).toSet(), hasLength(15));
  });
}
