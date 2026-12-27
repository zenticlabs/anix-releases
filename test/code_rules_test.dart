// Checks the coding rules that can be read off the source. The exceptions are
// known debt or have a reason: a new one needs a reason too, and one that is
// no longer needed fails until it is removed.

import 'dart:io';

import 'package:anix/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Rule = ({
  String name,
  bool Function(String path) appliesTo,
  RegExp forbidden,
  String instead,

  /// Files allowed to break it, and why.
  Map<String, String> exceptions,
});

bool _anywhere(String path) => true;

final List<_Rule> _rules = [
  (
    name: 'icons come from AppIcons',
    appliesTo: _anywhere,
    forbidden: RegExp(r'\bIcons\.\w'),
    instead: 'Add a semantic name to AppIcons',
    exceptions: {},
  ),
  (
    name: 'features take colors from the theme',
    appliesTo: (path) => path.startsWith('lib/ui/features/'),
    forbidden: RegExp(r'\bColor\(0x'),
    instead: 'Use an AppTheme token or the ColorScheme',
    exceptions: {
      'lib/ui/features/my_list/views/widgets/entry_card_shared.dart':
          'debt: list and release status colors without a token',
      'lib/ui/features/profile/views/widgets/profile_clean_poster_card.dart':
          'debt: dark veils over a cover without a token',
      'lib/ui/features/profile/views/widgets/profile_genre_overview_card.dart':
          'debt: genre palette without a token',
      'lib/ui/features/profile/views/widgets/stats/stats_formatters.dart':
          'debt: list status colors without a token',
    },
  ),
  (
    name: 'widgets listen with ListenableBuilder',
    appliesTo: _anywhere,
    forbidden: RegExp(r'\bcontext\.watch\s*[<(]'),
    instead: 'Providers only inject: context.read and a ListenableBuilder',
    exceptions: {},
  ),
  (
    name: 'no effect is computed live on every frame',
    appliesTo: _anywhere,
    forbidden: RegExp(r'\b(BackdropFilter|ImageFiltered|ColorFiltered)\('),
    instead: 'Bake it once with BakedImage',
    exceptions: {},
  ),
  (
    name: 'only services that own a connection use http',
    appliesTo: _anywhere,
    forbidden: RegExp('package:http/'),
    instead: 'AniList is reached through AniListGraphqlService.query',
    exceptions: {
      'lib/data/services/anilist_graphql_service.dart': 'the way to AniList',
      'lib/data/services/anix_forum_service.dart': "the way to AniX's forum",
      'lib/data/services/app_update_service.dart': 'reads the GitHub release',
      'lib/data/services/link_redirect_service.dart':
          'follows old Crunchyroll links',
      'lib/data/services/mal_import_service.dart': 'reads MyAnimeList',
    },
  ),
];

/// "About 500 lines", with some room so that a small fix never forces a split.
const int _maxLines = 550;

const Map<String, String> _longFiles = {
  'lib/routing/app_routes.dart': 'one entry per screen, read by name',
  'lib/ui/features/my_list/view_models/my_list_view_model.dart':
      'debt: split it when a change touches it',
};

void main() {
  final sources = {
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart')))
      file.path.replaceAll(r'\', '/'): file.readAsStringSync(),
  };

  void expectOnlyExceptions(
    Iterable<String> broken,
    Map<String, String> exceptions,
    String instead,
  ) {
    expect(
      broken.where((path) => !exceptions.containsKey(path)),
      isEmpty,
      reason: instead,
    );
    expect(
      exceptions.keys.where((path) => !broken.contains(path)),
      isEmpty,
      reason: 'No longer needed: remove the exception',
    );
  }

  for (final rule in _rules) {
    test(rule.name, () {
      final paths = sources.keys.where(rule.appliesTo);
      expect(paths, isNotEmpty);
      expectOnlyExceptions(
        paths.where((path) => rule.forbidden.hasMatch(sources[path]!)).toSet(),
        rule.exceptions,
        rule.instead,
      );
    });
  }

  test('network images are decoded at the size they are shown', () {
    expect(
      sources.keys.where(
        (path) =>
            sources[path]!.contains('CachedNetworkImage(') &&
            !sources[path]!.contains('memCacheWidth'),
      ),
      isEmpty,
      reason: 'Use MediaCover, or pass memCacheWidth',
    );
  });

  test('files stay short enough to read', () {
    expectOnlyExceptions(
      sources.keys
          .where((path) => !path.startsWith('lib/l10n/'))
          .where((path) => '\n'.allMatches(sources[path]!).length > _maxLines)
          .toSet(),
      _longFiles,
      'Split it along a natural seam (over $_maxLines lines)',
    );
  });

  test('testing flags are off', () {
    expect(AppConfig.forceAppearanceSetupOnLaunch, isFalse);
  });
}
