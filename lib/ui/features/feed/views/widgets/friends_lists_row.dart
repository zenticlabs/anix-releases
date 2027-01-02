import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/feed/views/widgets/friends_lists_line.dart';
import 'package:flutter/material.dart';

/// Whose list to open: a face, a name and one quiet [line].
class FriendsListsRow extends StatelessWidget {
  const FriendsListsRow({
    super.key,
    required this.user,
    required this.line,
    required this.onTap,
  });

  final SocialUserSummary user;
  final String? line;
  final VoidCallback onTap;

  static const double picture = 48;

  @override
  Widget build(BuildContext context) => FriendsListsLine(
    leading: MediaCover.avatar(imageUrl: user.avatarUrl, size: picture),
    title: user.name,
    line: line,
    onTap: onTap,
  );
}
