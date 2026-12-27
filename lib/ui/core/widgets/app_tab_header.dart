import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The title row at the top of the main tabs.
class AppTabHeader extends StatelessWidget {
  const AppTabHeader({
    super.key,
    required this.title,
    this.titles,
    this.trailing,
  });

  final String title;

  /// In place of [title], when the tab has more than one page (`TabTitles`).
  final Widget? titles;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // A button's box is 4 px inside its touch area: it ends at the margin.
      padding: EdgeInsets.fromLTRB(16, 12, trailing == null ? 16 : 12, 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child:
                  titles ??
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.tabTitleStyle,
                  ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
