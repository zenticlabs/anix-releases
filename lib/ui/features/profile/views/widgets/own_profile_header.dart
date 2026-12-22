import 'package:anix/domain/models/user_profile_data.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_hero_header.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_identity_block.dart';
import 'package:flutter/material.dart';

/// The top of the viewer's own profile: their art, name and connections.
class OwnProfileHeader extends StatelessWidget {
  const OwnProfileHeader({
    super.key,
    required this.data,
    required this.heroPick,
    required this.error,
    required this.onRetry,
    required this.isAboutExpanded,
    required this.onToggleAbout,
    required this.onOpenSettings,
    required this.onTapAvatar,
    required this.onOpenUrl,
    required this.onOpenUser,
    required this.onCompare,
  });

  final FullUserProfileData data;

  /// Which favourite's cover stands in for a missing banner.
  final int heroPick;

  /// Why the last refresh failed, over what was saved.
  final Object? error;
  final VoidCallback onRetry;
  final bool isAboutExpanded;
  final VoidCallback onToggleAbout;
  final VoidCallback onOpenSettings;
  final VoidCallback onTapAvatar;
  final ValueChanged<String> onOpenUrl;
  final ValueChanged<String> onOpenUser;
  final ValueChanged<String> onCompare;

  @override
  Widget build(BuildContext context) {
    final profile = data.profile;
    return ProfileHeroHeader(
      bannerUrl: profile.bannerUrl,
      fallbackCoverUrl: data.favourites.anime.isEmpty
          ? null
          : data
                .favourites
                .anime[heroPick % data.favourites.anime.length]
                .bestCover,
      avatarUrl: profile.avatarUrl,
      actions: [
        if (data.siteUrl != null && data.siteUrl!.isNotEmpty)
          IconButton(
            onPressed: () => onOpenUrl(data.siteUrl!),
            icon: const Icon(AppIcons.openExternal, size: 20),
            tooltip: context.l10n.openOnAniList,
          ),
        IconButton(
          onPressed: onOpenSettings,
          icon: const Icon(AppIcons.settings),
          tooltip: context.l10n.settings,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: InlineErrorBanner(
                error: error!,
                showsSaved: true,
                onRetry: onRetry,
              ),
            ),
          ProfileIdentityBlock(
            centered: true,
            data: data,
            isOwnProfile: true,
            onTapAvatar: onTapAvatar,
            aboutExpanded: isAboutExpanded,
            onToggleAbout: onToggleAbout,
            onTapFollowers: () => AppRoutes.userConnections(
              context,
              userId: profile.id,
              username: profile.name,
              followersCount: data.followersCount,
              followingCount: data.followingCount,
              initialShowFollowers: true,
              onSelectProfile: onOpenUser,
              onSelectCompare: onCompare,
            ),
            onTapFollowing: () => AppRoutes.userConnections(
              context,
              userId: profile.id,
              username: profile.name,
              followersCount: data.followersCount,
              followingCount: data.followingCount,
              initialShowFollowers: false,
              onSelectProfile: onOpenUser,
              onSelectCompare: onCompare,
            ),
          ),
        ],
      ),
    );
  }
}
