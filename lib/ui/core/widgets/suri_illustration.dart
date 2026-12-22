import 'package:anix/domain/models/anilist_exception.dart';
import 'package:flutter/material.dart';

/// Poses of Suri, the AniX mascot, bundled in `assets/images/suri/`.
///
/// Source art (1024 px PNG) lives outside the repo; each pose is cropped to
/// the shared 832 px content box, so all poses keep the same scale, then
/// exported as 512 px WebP.
enum SuriPose {
  invite('invite'),
  notebook('notebook'),
  searchNoResults('search_no_results'),
  emptyList('empty_list'),
  allCaughtUp('all_caught_up'),
  offline('offline'),
  adjustingFilters('adjusting_filters'),
  emptyCalendar('empty_calendar'),
  tryAgain('try_again'),
  detailsUnavailable('details_unavailable'),
  emptyFeed('empty_feed'),
  findingPeople('finding_people'),
  duoNoShared('duo_no_shared'),
  duoShared('duo_shared'),
  stats('stats'),
  linkingAccount('linking_account'),
  appearance('appearance'),
  importingList('importing_list'),
  importFinished('import_finished'),
  importInterrupted('import_interrupted'),
  topScore('top_score'),
  cheering('cheering'),
  postSent('post_sent'),
  saved('saved'),
  socialHeart('social_heart'),
  checklist('checklist'),

  /// Winking, open hand forward. Cut flat at the waist and flush with the
  /// bottom of its box: stand her on an edge.
  suggesting('suggesting');

  const SuriPose(this.fileName);

  final String fileName;

  String get assetPath => 'assets/images/suri/$fileName.webp';

  /// Pose for a failed load: [offline] when the network is the problem,
  /// [tryAgain] for anything else.
  static SuriPose forError(Object error) {
    if (error is AniListException) {
      switch (error.code) {
        case AniListErrorCode.offline:
        case AniListErrorCode.timeout:
        case AniListErrorCode.unreachable:
          return SuriPose.offline;
        default:
          return SuriPose.tryAgain;
      }
    }
    return SuriPose.tryAgain;
  }
}

/// Decorative illustration of Suri. Hidden from screen readers: the text
/// next to it carries the meaning.
class SuriIllustration extends StatelessWidget {
  const SuriIllustration({super.key, required this.pose, this.size = 136});

  final SuriPose pose;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Image.asset(
        pose.assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        // Missing or undecodable art must never break the screen around it.
        errorBuilder: (_, _, _) => SizedBox.square(dimension: size),
      ),
    );
  }
}
