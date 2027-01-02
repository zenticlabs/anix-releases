import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/utils/list_time.dart';
import 'package:flutter_test/flutter_test.dart';

MediaListEntry _entry({
  int progress = 0,
  int? episodes,
  int? duration = 24,
  int? next,
}) => MediaListEntry(
  id: 1,
  mediaId: 1,
  status: MediaListStatus.current,
  score: 0,
  progress: progress,
  media: Media(
    id: 1,
    type: MediaType.anime,
    title: const MediaTitle(userPreferred: 'A'),
    episodes: episodes,
    duration: duration,
    nextAiringEpisode: next == null
        ? null
        : AiringEpisode(airingAt: 4102444800, episode: next),
  ),
);

void main() {
  test('a title without an end counts only what is out', () {
    expect(ListTime.unitsLeft(_entry(progress: 12, episodes: 28)), 16);
    expect(ListTime.unitsLeft(_entry(progress: 1168, next: 1171)), 2);
    expect(ListTime.unitsLeft(_entry(progress: 5)), 0);
  });

  test('hours are whole, and never none while something is left', () {
    expect(ListTime.hoursLeft([_entry(progress: 12, episodes: 28)]), 6);
    expect(ListTime.hoursLeft([_entry(episodes: 1, duration: 5)]), 1);
    expect(ListTime.hoursLeft([_entry(episodes: 12, duration: null)]), 0);
    expect(ListTime.hoursSeen([_entry(progress: 10, episodes: 28)]), 4);
  });
}
