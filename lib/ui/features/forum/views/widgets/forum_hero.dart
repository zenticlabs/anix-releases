import 'package:anix/domain/utils/forum_front.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/tab_faces.dart';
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
    this.onShowNews,
  });

  final ForumFront front;

  /// The titles of the tab's pages (`TabTitles`).
  final Widget titles;
  final String line;

  /// Brings the answers that came meanwhile, when there are any: the line
  /// says so, and the whole top takes the tap.
  final VoidCallback? onShowNews;

  @override
  Widget build(BuildContext context) {
    final showNews = onShowNews;
    if (showNews == null) return _hero(TabHeroLine(line), context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: showNews,
      child: _hero(
        Semantics(
          button: true,
          onTap: showNews,
          child: Text(
            context.l10n.forumShowNews,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TabHero.lineStyle.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        context,
      ),
    );
  }

  Widget _hero(Widget line, BuildContext context) => TabHero(
    picture: TabPictureSwitch(media: front.picture),
    leading: TabFaces(
      urls: [for (final user in front.lastRepliers) user.avatarUrl],
    ),
    title: context.l10n.forumTitle,
    titles: titles,
    line: line,
  );
}
