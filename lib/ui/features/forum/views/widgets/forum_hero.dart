import 'package:anix/domain/utils/forum_front.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/face_fan.dart';
import 'package:anix/ui/core/tabs/tab_hero.dart';
import 'package:anix/ui/core/tabs/tab_picture_switch.dart';
import 'package:flutter/material.dart';

/// The top of both forums: the picture and the last faces of AniList's.
class ForumHero extends StatelessWidget {
  const ForumHero({
    super.key,
    required this.front,
    required this.titles,
    required this.line,
  });

  final ForumFront front;

  /// The titles of the tab's pages (`TabTitles`).
  final Widget titles;
  final String line;

  @override
  Widget build(BuildContext context) => TabHero(
    picture: TabPictureSwitch(media: front.picture, sharpCover: true),
    leading: front.lastRepliers.isEmpty
        ? const SizedBox(height: 64)
        : FaceFan(
            urls: [for (final user in front.lastRepliers) user.avatarUrl],
            size: const Size.square(64),
            step: 40,
          ),
    title: context.l10n.forumTitle,
    titles: titles,
    line: TabHeroLine(line),
  );
}
