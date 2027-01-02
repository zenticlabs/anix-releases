import 'package:anix/domain/models/fuzzy_date.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/utils/json_reading.dart';

enum MediaListStatus {
  current('CURRENT'),
  planning('PLANNING'),
  completed('COMPLETED'),
  paused('PAUSED'),
  dropped('DROPPED'),
  repeating('REPEATING');

  const MediaListStatus(this.apiValue);

  final String apiValue;

  static MediaListStatus fromApi(String? value) {
    for (final status in MediaListStatus.values) {
      if (status.apiValue == value) return status;
    }
    return MediaListStatus.current;
  }
}

class MediaListEntry {
  const MediaListEntry({
    required this.id,
    required this.mediaId,
    required this.status,
    required this.score,
    required this.progress,
    this.progressVolumes = 0,
    this.repeat = 0,
    this.notes,
    this.isPrivate = false,
    this.startedAt = FuzzyDate.empty,
    this.completedAt = FuzzyDate.empty,
    this.updatedAt = 0,
    this.createdAt = 0,
    required this.media,
    this.customLists = const [],
    this.advancedScores = const {},
  });

  final int id;
  final int mediaId;
  final MediaListStatus status;
  final double score;
  final int progress;
  final int progressVolumes;
  final int repeat;
  final String? notes;
  final bool isPrivate;
  final FuzzyDate startedAt;
  final FuzzyDate completedAt;
  final int updatedAt;

  /// When it was put on the list; zero when it wasn't asked.
  final int createdAt;
  final Media media;

  /// The lists of their own the user put this title in on AniList.
  final List<String> customLists;

  /// The score of each advanced scoring category, by its name (only when
  /// the user scores by categories).
  final Map<String, double> advancedScores;

  /// How far along the entry is, out of the total or, while that is unknown,
  /// of the episodes aired so far. Null when neither is known.
  double? get progressRatio {
    final total = media.totalUnits ?? media.airedEpisodes;
    if (total == null || total <= 0) return null;
    return (progress / total).clamp(0.0, 1.0);
  }

  /// Every episode out so far is watched and the next one hasn't aired.
  bool get isCaughtUp {
    final next = media.nextAiringEpisode;
    return next != null &&
        progress >= next.episode - 1 &&
        next.airingDateTime.isAfter(DateTime.now());
  }

  /// Nothing to watch yet: not released, or caught up until the next episode.
  bool get isWaiting => !media.isReleased || isCaughtUp;

  /// Being watched, now or after a break, so new episodes matter.
  bool get isFollowed => switch (status) {
    MediaListStatus.current ||
    MediaListStatus.repeating ||
    MediaListStatus.paused => true,
    _ => false,
  };

  /// Every episode or chapter is marked, yet the title is still among those
  /// being watched. Marking the last one in the app completes it; AniList's
  /// site and other apps may not, nor a total known only later.
  bool get isLeftFinished {
    final total = media.totalUnits;
    return status == MediaListStatus.current &&
        media.isReleased &&
        total != null &&
        total > 0 &&
        progress >= total;
  }

  /// Whether one more episode or chapter can be marked now.
  bool get canStep {
    final total = media.totalUnits;
    return status != MediaListStatus.planning &&
        status != MediaListStatus.completed &&
        media.isReleased &&
        !isCaughtUp &&
        (total == null || progress < total);
  }

  MediaListEntry copyWith({
    int? id,
    int? mediaId,
    MediaListStatus? status,
    double? score,
    int? progress,
    int? progressVolumes,
    int? repeat,
    String? notes,
    bool? isPrivate,
    FuzzyDate? startedAt,
    FuzzyDate? completedAt,
    int? updatedAt,
    int? createdAt,
    Media? media,
    List<String>? customLists,
    Map<String, double>? advancedScores,
  }) {
    return MediaListEntry(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      status: status ?? this.status,
      score: score ?? this.score,
      progress: progress ?? this.progress,
      progressVolumes: progressVolumes ?? this.progressVolumes,
      repeat: repeat ?? this.repeat,
      notes: notes ?? this.notes,
      isPrivate: isPrivate ?? this.isPrivate,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdAt: createdAt ?? this.createdAt,
      media: media ?? this.media,
      customLists: customLists ?? this.customLists,
      advancedScores: advancedScores ?? this.advancedScores,
    );
  }

  factory MediaListEntry.fromJson(Map<String, dynamic> json) {
    final media = Media.fromJson(json.object('media'));
    return MediaListEntry(
      id: json.integer('id'),
      mediaId: json.integer('mediaId', media.id),
      status: MediaListStatus.fromApi(json.textOrNull('status')),
      score: json.decimal('score'),
      progress: json.integer('progress'),
      progressVolumes: json.integer('progressVolumes'),
      repeat: json.integer('repeat'),
      notes: json.textOrNull('notes'),
      isPrivate: json.flag('private'),
      startedAt: FuzzyDate.fromJson(json['startedAt']),
      completedAt: FuzzyDate.fromJson(json['completedAt']),
      updatedAt: json.integer('updatedAt'),
      createdAt: json.integer('createdAt'),
      media: media,
      advancedScores: _parseAdvancedScores(json['advancedScores']),
    );
  }

  static Map<String, double> _parseAdvancedScores(Object? json) {
    if (json is! Map) return const {};
    return {
      for (final e in json.entries)
        if (e.key is String && e.value is num)
          e.key as String: (e.value as num).toDouble(),
    };
  }
}
