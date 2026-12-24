import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Switches between anime (theme primary) and manga (theme secondary): two
/// icons, the chosen one colored on a gray pill.
class MediaTypeSelector extends StatelessWidget {
  const MediaTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final MediaType selected;
  final ValueChanged<MediaType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget side(MediaType type, IconData icon, String label, Color accent) {
      final isSelected = type == selected;
      return Tooltip(
        message: label,
        child: Semantics(
          button: true,
          selected: isSelected,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: isSelected
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onChanged(type);
                  },
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 42,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.borderSubtle
                        : AppTheme.borderSubtle.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: isSelected ? accent : AppTheme.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        side(MediaType.anime, AppIcons.anime, l10n.anime, scheme.primary),
        side(MediaType.manga, AppIcons.manga, l10n.manga, scheme.secondary),
      ],
    );
  }
}
