import 'package:anix/data/repositories/forum_repository.dart';
import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/domain/utils/anilist_link.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

/// Opens the links people write in their texts.
abstract final class LinkRoutes {
  /// What the app has a screen for opens in it; the rest, outside.
  /// [fromMediaId] is the title whose page is already open below, for the
  /// sheets of people.
  static Future<void> open(
    BuildContext context,
    String url, {
    int? fromMediaId,
  }) async {
    final link = AniListLink.tryParse(url);
    switch (link?.kind) {
      case AniListLinkKind.media:
        return AppRoutes.mediaDetail(
          context,
          Media(
            id: link!.id,
            type: link.mediaType,
            title: MediaTitle(userPreferred: link.name),
          ),
        );
      case AniListLinkKind.character:
        return AppRoutes.character(
          context,
          UserCharacterFavourite(id: link!.id, name: link.name, siteUrl: url),
          fromMediaId: fromMediaId,
        );
      case AniListLinkKind.staff:
        return AppRoutes.staff(
          context,
          UserStaffFavourite(id: link!.id, name: link.name, siteUrl: url),
          fromMediaId: fromMediaId,
        );
      case AniListLinkKind.user:
        return AppRoutes.userProfile(context, link!.name);
      case AniListLinkKind.activity:
        return AppRoutes.activityById(context, link!.id);
      case AniListLinkKind.thread
          when context.read<ForumRepository>().isAvailable:
        return AppRoutes.forumThread(
          context,
          ForumThread(
            id: link!.id,
            title: '',
            user: const SocialUserSummary(id: 0, name: ''),
          ),
          commentId: link.commentId,
        );
      case AniListLinkKind.thread || null:
        await openExternalLink(context, url);
    }
  }
}
