import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/anix_forum_exception.dart';
import 'package:flutter/material.dart';

/// Poses of Suri, the AniX mascot, bundled in `assets/images/suri/`.
///
/// Source art (1024 px PNG) lives outside the repo; each pose is cropped to
/// the shared 832 px content box, so all poses keep the same scale, then
/// exported as 512 px WebP.
enum SuriPose {
  notebook('notebook'),

  /// With a question mark: nothing to show in a list, search, feed or
  /// statistics.
  searchNoResults('search_no_results'),
  emptyList('empty_list'),
  allCaughtUp('all_caught_up'),
  offline('offline'),
  emptyCalendar('empty_calendar'),
  tryAgain('try_again'),
  stats('stats'),
  linkingAccount('linking_account'),
  appearance('appearance'),
  importingList('importing_list'),
  topScore('top_score'),
  cheering('cheering'),
  postSent('post_sent'),
  saved('saved'),
  socialHeart('social_heart'),

  /// The two reactions of the shared Duo image, also used on the Duo screen.
  duoMatch('suri_match', folder: 'share_card'),
  duoApart('suri_apart', folder: 'share_card'),

  /// Winking, open hand forward. Cut flat at the waist and flush with the
  /// bottom of its box: stand her on an edge.
  suggesting('suggesting'),

  /// The ones of the card after signing in, cut as [suggesting]: with only her
  /// head and hands over the edge, holding the bottom bar, and seeing a new
  /// episode on her phone.
  peeking('peeking'),
  placingNavBar('placing_nav_bar'),
  newEpisode('new_episode');

  const SuriPose(this.fileName, {this.folder = 'suri'});

  final String fileName;
  final String folder;

  String get assetPath => 'assets/images/$folder/$fileName.webp';

  /// Pose for a failed load: [offline] when the network is the problem,
  /// [searchNoResults] for a user that doesn't exist, [tryAgain] for anything
  /// else.
  static SuriPose forError(Object error) {
    if (error is AniXForumException &&
        error.code == AniXForumErrorCode.offline) {
      return SuriPose.offline;
    }
    if (error is AniListException) {
      switch (error.code) {
        case AniListErrorCode.offline:
        case AniListErrorCode.timeout:
        case AniListErrorCode.unreachable:
          return SuriPose.offline;
        case AniListErrorCode.userNotFound:
          return SuriPose.searchNoResults;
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
