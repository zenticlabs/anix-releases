import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A type of thread as a block to tap: its icon, with [count] beside it, over
/// its name and [hint]. [isWide] puts it all on one line.
class AniXTypeTile extends StatelessWidget {
  const AniXTypeTile({
    super.key,
    required this.type,
    required this.label,
    required this.onTap,
    this.count,
    this.hint = '',
    this.isWide = false,
  });

  final AniXThreadType type;
  final String label;
  final VoidCallback onTap;
  final int? count;
  final String hint;
  final bool isWide;

  static IconData _iconOf(AniXThreadType type) => switch (type) {
    AniXThreadType.suggestion => AppIcons.idea,
    AniXThreadType.problem => AppIcons.bug,
    AniXThreadType.question => AppIcons.help,
    AniXThreadType.criticism => AppIcons.criticism,
    AniXThreadType.other => AppIcons.comment,
  };

  @override
  Widget build(BuildContext context) {
    final icon = Icon(_iconOf(type), size: 24, color: AppTheme.textSecondary);
    final name = Text(
      label,
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
      ),
    );
    final number = count == null
        ? null
        : Text(
            '$count',
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
              fontFeatures: AppTheme.tabularFigures,
            ),
          );
    return Semantics(
      button: true,
      child: Material(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: isWide ? 58 : 92),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 15,
                vertical: isWide ? 10 : 15,
              ),
              child: isWide
                  ? Row(
                      children: [
                        icon,
                        const SizedBox(width: 12),
                        Expanded(child: name),
                        ?number,
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      // Names stay level when only one of two hints wraps.
                      mainAxisAlignment: hint.isEmpty
                          ? MainAxisAlignment.spaceBetween
                          : MainAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [icon, ?number],
                        ),
                        const SizedBox(height: 10),
                        name,
                        if (hint.isNotEmpty)
                          Text(
                            hint,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The four main types two by two, then the rest on a line of its own.
class AniXTypeGrid extends StatelessWidget {
  const AniXTypeGrid({super.key, required this.tileOf});

  /// The tile of a type; null leaves out the last line.
  final AniXTypeTile? Function(AniXThreadType type, {required bool isWide})
  tileOf;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    Widget row(AniXThreadType left, AniXThreadType right) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          Expanded(child: tileOf(left, isWide: false) ?? const SizedBox()),
          Expanded(child: tileOf(right, isWide: false) ?? const SizedBox()),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        row(AniXThreadType.suggestion, AniXThreadType.problem),
        row(AniXThreadType.question, AniXThreadType.criticism),
        ?tileOf(AniXThreadType.other, isWide: true),
      ],
    );
  }
}
