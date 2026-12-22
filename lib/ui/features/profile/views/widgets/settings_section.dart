import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A group of settings rows in one block, under an optional title.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    this.title,
    required this.children,
    this.dividerIndent = 64,
    this.plain = false,
    this.footer,
  });

  final String? title;
  final List<Widget> children;

  /// Where the hairlines between rows start: past the icon, or at the text
  /// in rows without one.
  final double dividerIndent;

  /// The children sit on the page under the title, without the block or
  /// hairlines (pickers such as the theme grid).
  final bool plain;

  /// A short note under the block (where the settings are saved).
  final String? footer;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();

    final separated = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        separated.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: dividerIndent,
            color: AppTheme.borderSubtle.withValues(alpha: 0.65),
          ),
        );
      }
      separated.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null && title!.trim().isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title!,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ],
        if (plain)
          ...children
        else
          // A solid group (a Material, so the tiles' ink shows), no glass.
          Material(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Column(mainAxisSize: MainAxisSize.min, children: separated),
          ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, 6, 0),
            child: Text(
              footer!,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: AppTheme.textMuted,
              ),
            ),
          ),
      ],
    );
  }
}
