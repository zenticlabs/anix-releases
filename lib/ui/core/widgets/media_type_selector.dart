import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Sliding pill that switches between anime (theme primary) and manga (theme
/// secondary).
class MediaTypeSelector extends StatelessWidget {
  const MediaTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
  });

  final MediaType selected;
  final ValueChanged<MediaType> onChanged;
  final bool compact;

  /// Around the colored pill; part of each side's touch area.
  static const double _inset = 4;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isAnime = selected == MediaType.anime;

    return IntrinsicWidth(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderSubtle),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(_inset),
                child: AnimatedAlign(
                  alignment: isAnime
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    heightFactor: 1.0,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: isAnime ? scheme.primary : scheme.secondary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: _SegmentItem(
                    edge: const EdgeInsets.fromLTRB(_inset, _inset, 0, _inset),
                    icon: AppIcons.anime,
                    label: context.l10n.anime,
                    selected: isAnime,
                    compact: compact,
                    activeColor: scheme.onPrimary,
                    onTap: () {
                      if (isAnime) return;
                      HapticFeedback.selectionClick();
                      onChanged(MediaType.anime);
                    },
                  ),
                ),
                Expanded(
                  child: _SegmentItem(
                    edge: const EdgeInsets.fromLTRB(0, _inset, _inset, _inset),
                    icon: AppIcons.manga,
                    label: context.l10n.manga,
                    selected: !isAnime,
                    compact: compact,
                    activeColor: scheme.onSecondary,
                    onTap: () {
                      if (!isAnime) return;
                      HapticFeedback.selectionClick();
                      onChanged(MediaType.manga);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.edge,
    required this.icon,
    required this.label,
    required this.selected,
    required this.compact,
    required this.activeColor,
    required this.onTap,
  });

  /// From the pill to the edge of the box.
  final EdgeInsets edge;
  final IconData icon;
  final String label;
  final bool selected;
  final bool compact;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? activeColor : AppTheme.textSecondary;
    if (compact) {
      return Tooltip(
        message: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding:
                edge + const EdgeInsets.symmetric(horizontal: 11, vertical: 12),
            child: Icon(icon, size: 18, color: fg),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: edge + const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Center(
          widthFactor: 1,
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 160),
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 13,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
              color: fg,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}
