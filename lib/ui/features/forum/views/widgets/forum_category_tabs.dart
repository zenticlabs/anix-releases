import 'package:anix/domain/models/forum_category.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/underline_tabs.dart';
import 'package:flutter/material.dart';

/// The categories of AniList's forum over its list, all of them first. The
/// episodes have their own row over it.
class ForumCategoryTabs extends StatelessWidget {
  const ForumCategoryTabs({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  /// Null for all of them.
  final ForumCategory? selected;
  final ValueChanged<ForumCategory?> onSelect;

  static final List<ForumCategory?> _shown = [
    null,
    for (final category in ForumCategory.values)
      if (category != ForumCategory.releases) category,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UnderlineTabs(
      inset: 16,
      tabs: [
        for (final category in _shown)
          UnderlineTab(category?.label(l10n) ?? l10n.forumCategoryAll),
      ],
      selectedIndex: _shown.indexOf(selected),
      onSelect: (index) => onSelect(_shown[index]),
    );
  }
}
