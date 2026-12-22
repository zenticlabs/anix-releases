import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The drag handle at the top of a bottom sheet.
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.borderSubtle,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
