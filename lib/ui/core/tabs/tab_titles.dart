import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The titles of the pages a main tab has, side by side in place of its
/// title: the one on screen in white, the others in grey. They shrink rather
/// than leave the line.
class TabTitles extends StatelessWidget {
  const TabTitles({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.news,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  /// The page with something new, marked with a dot, and what the dot says.
  final ({int index, String label})? news;

  static const double _gap = 16;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.bottomLeft,
    child: Row(
      children: [
        for (final (index, label) in labels.indexed)
          Semantics(
            button: true,
            selected: index == selected,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: index == selected
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onSelect(index);
                    },
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.bottomLeft,
                padding: EdgeInsets.only(
                  right: index < labels.length - 1 ? _gap : 0,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 26,
                        height: 1.14,
                        fontWeight: FontWeight.w800,
                        color: index == selected
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    if (news case final news? when news.index == index)
                      Semantics(
                        label: news.label,
                        child: Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 4, top: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
