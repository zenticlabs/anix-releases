/// Scoring a title by categories (story, visuals…), in one list type.
class AdvancedScoring {
  const AdvancedScoring({this.enabled = false, this.categories = defaults});

  final bool enabled;
  final List<String> categories;

  /// AniList's own categories.
  static const defaults = [
    'Story',
    'Characters',
    'Visuals',
    'Audio',
    'Enjoyment',
  ];

  /// The formats advanced scoring works with (not stars or smileys).
  static bool supports(String scoreFormat) =>
      scoreFormat == 'POINT_100' ||
      scoreFormat == 'POINT_10_DECIMAL' ||
      scoreFormat == 'POINT_10';

  /// The overall score for [scores]: the mean of the categories scored,
  /// in [scoreFormat]'s steps; 0 when none is.
  static double overall(Iterable<double> scores, String scoreFormat) {
    final given = scores.where((s) => s > 0).toList();
    if (given.isEmpty) return 0;
    final mean = given.reduce((a, b) => a + b) / given.length;
    return scoreFormat == 'POINT_10_DECIMAL'
        ? (mean * 10).round() / 10
        : mean.roundToDouble();
  }

  factory AdvancedScoring.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const AdvancedScoring();
    final names = json['advancedScoring'];
    final categories = names is List
        ? [
            for (final n in names)
              if (n is String && n.trim().isNotEmpty) n.trim(),
          ]
        : <String>[];
    return AdvancedScoring(
      enabled: json['advancedScoringEnabled'] == true,
      categories: categories.isEmpty ? defaults : categories,
    );
  }

  Map<String, dynamic> toInput() => {
    'advancedScoringEnabled': enabled,
    'advancedScoring': categories,
  };

  AdvancedScoring copyWith({bool? enabled, List<String>? categories}) =>
      AdvancedScoring(
        enabled: enabled ?? this.enabled,
        categories: categories ?? this.categories,
      );

  @override
  bool operator ==(Object other) =>
      other is AdvancedScoring &&
      other.enabled == enabled &&
      _sameList(other.categories, categories);

  @override
  int get hashCode => Object.hash(enabled, Object.hashAll(categories));

  static bool _sameList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The AniList account settings the app lets the user change: how scores
/// are written, which title and name forms AniList answers with, and adult
/// content. Values are AniList's enum names.
class AccountOptions {
  const AccountOptions({
    this.scoreFormat = 'POINT_10_DECIMAL',
    this.titleLanguage = 'ROMAJI',
    this.staffNameLanguage = 'ROMAJI_WESTERN',
    this.displayAdultContent = false,
    this.animeScoring = const AdvancedScoring(),
    this.mangaScoring = const AdvancedScoring(),
  });

  final String scoreFormat;
  final String titleLanguage;
  final String staffNameLanguage;
  final bool displayAdultContent;

  /// Advanced scoring of the anime and the manga list (AniList keeps them
  /// apart; Settings sets both at once).
  final AdvancedScoring animeScoring;
  final AdvancedScoring mangaScoring;

  /// The score formats, most precise first.
  static const scoreFormats = [
    'POINT_100',
    'POINT_10_DECIMAL',
    'POINT_10',
    'POINT_5',
    'POINT_3',
  ];

  /// The title languages offered. AniList also has "stylised" variants
  /// (set on its site); they read as their base language here and stay as
  /// they are until another one is picked.
  static const titleLanguages = ['ROMAJI', 'ENGLISH', 'NATIVE'];

  static const staffNameLanguages = ['ROMAJI_WESTERN', 'ROMAJI', 'NATIVE'];

  /// [titleLanguage] without the "_STYLISED" suffix.
  String get baseTitleLanguage => titleLanguage.replaceAll('_STYLISED', '');

  factory AccountOptions.fromViewerJson(Map<String, dynamic> viewer) {
    final rawOptions = viewer['options'];
    final options = rawOptions is Map<String, dynamic>
        ? rawOptions
        : const <String, dynamic>{};
    final rawList = viewer['mediaListOptions'];
    final list = rawList is Map<String, dynamic>
        ? rawList
        : const <String, dynamic>{};
    String text(Object? value, String fallback) =>
        value is String && value.isNotEmpty ? value : fallback;
    return AccountOptions(
      scoreFormat: text(list['scoreFormat'], 'POINT_10_DECIMAL'),
      titleLanguage: text(options['titleLanguage'], 'ROMAJI'),
      staffNameLanguage: text(options['staffNameLanguage'], 'ROMAJI_WESTERN'),
      displayAdultContent: options['displayAdultContent'] == true,
      animeScoring: AdvancedScoring.fromJson(list['animeList']),
      mangaScoring: AdvancedScoring.fromJson(list['mangaList']),
    );
  }

  AccountOptions copyWith({
    String? scoreFormat,
    String? titleLanguage,
    String? staffNameLanguage,
    bool? displayAdultContent,
    AdvancedScoring? animeScoring,
    AdvancedScoring? mangaScoring,
  }) => AccountOptions(
    scoreFormat: scoreFormat ?? this.scoreFormat,
    titleLanguage: titleLanguage ?? this.titleLanguage,
    staffNameLanguage: staffNameLanguage ?? this.staffNameLanguage,
    displayAdultContent: displayAdultContent ?? this.displayAdultContent,
    animeScoring: animeScoring ?? this.animeScoring,
    mangaScoring: mangaScoring ?? this.mangaScoring,
  );

  /// The `UpdateUser` variables that turn this into [next]: only what
  /// changed.
  Map<String, dynamic> changesTo(AccountOptions next) => {
    if (next.scoreFormat != scoreFormat) 'scoreFormat': next.scoreFormat,
    if (next.titleLanguage != titleLanguage)
      'titleLanguage': next.titleLanguage,
    if (next.staffNameLanguage != staffNameLanguage)
      'staffNameLanguage': next.staffNameLanguage,
    if (next.displayAdultContent != displayAdultContent)
      'displayAdultContent': next.displayAdultContent,
    if (next.animeScoring != animeScoring)
      'animeListOptions': next.animeScoring.toInput(),
    if (next.mangaScoring != mangaScoring)
      'mangaListOptions': next.mangaScoring.toInput(),
  };

  @override
  bool operator ==(Object other) =>
      other is AccountOptions &&
      other.scoreFormat == scoreFormat &&
      other.titleLanguage == titleLanguage &&
      other.staffNameLanguage == staffNameLanguage &&
      other.displayAdultContent == displayAdultContent &&
      other.animeScoring == animeScoring &&
      other.mangaScoring == mangaScoring;

  @override
  int get hashCode => Object.hash(
    scoreFormat,
    titleLanguage,
    staffNameLanguage,
    displayAdultContent,
    animeScoring,
    mangaScoring,
  );
}
