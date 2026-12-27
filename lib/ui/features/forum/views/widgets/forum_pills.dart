import 'package:anix/domain/models/social_page.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/tabs/pill_row.dart';
import 'package:flutter/material.dart';

/// Changes between AniList's forum and AniX's own; for who speaks for AniX,
/// [onModerate] opens what waits ([waiting]).
class ForumPills extends StatelessWidget {
  const ForumPills({
    super.key,
    required this.page,
    required this.onSelect,
    this.waiting = 0,
    this.onModerate,
  });

  final SocialPage page;
  final ValueChanged<SocialPage> onSelect;
  final int waiting;
  final VoidCallback? onModerate;

  static const List<SocialPage> _forums = [
    SocialPage.aniListForum,
    SocialPage.aniXForum,
  ];

  @override
  Widget build(BuildContext context) => PillRow(
    labels: [
      'AniList',
      'AniX',
      if (onModerate != null)
        [context.l10n.aniXModeration, if (waiting > 0) '$waiting'].join(' '),
    ],
    selected: _forums.indexOf(page),
    onSelect: (index) =>
        index < _forums.length ? onSelect(_forums[index]) : onModerate?.call(),
  );
}
