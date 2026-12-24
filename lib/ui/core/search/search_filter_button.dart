import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/search/search_pill.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Round, beside a search: opens its sort and filters and tells how many
/// filters are in use.
class SearchFilterButton extends StatelessWidget {
  const SearchFilterButton({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  void _press() {
    HapticFeedback.selectionClick();
    onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = count > 0 ? scheme.primary : AppTheme.textPrimary;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: _press,
          tooltip: context.l10n.sortAndFilter,
          style: IconButton.styleFrom(
            backgroundColor: AppTheme.surfaceElevated,
            fixedSize: const Size.square(SearchPill.height),
            shape: const CircleBorder(),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: Icon(AppIcons.filters, size: 21, color: color),
        ),
        if (count > 0)
          Positioned(
            top: -2,
            right: -2,
            child: IgnorePointer(
              child: Container(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '$count',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
