import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Makes the chips below it flat filled pills (no glass border, no check
/// mark); the selected one takes the accent fill. Used by filter sheets
/// and the choice sheet of `ChoiceField`.
class FlatChipTheme extends StatelessWidget {
  const FlatChipTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(
        chipTheme: theme.chipTheme.copyWith(
          backgroundColor: AppTheme.surfaceCard,
          selectedColor: theme.colorScheme.primary,
          showCheckmark: false,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          // The selected pill takes the accent's contrast color (dark text
          // on light accents like amber), the others plain text.
          labelStyle: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: WidgetStateColor.resolveWith(
              (states) => states.contains(WidgetState.selected)
                  ? theme.colorScheme.onPrimary
                  : AppTheme.textPrimary,
            ),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          secondaryLabelStyle: TextStyle(
            fontFamily: AppTheme.fontFamily,
            color: theme.colorScheme.onPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      child: child,
    );
  }
}
