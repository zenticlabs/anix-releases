import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The state of a thread or reply, after a dot of its color, then [detail].
class AniXState extends StatelessWidget {
  const AniXState({
    super.key,
    required this.label,
    required this.color,
    this.detail = '',
  });

  AniXState.of(
    BuildContext context,
    AniXThread thread, {
    super.key,
    this.detail = '',
  }) : label = thread.stateLabel(context.l10n),
       color = _colorOf(thread);

  final String label;
  final Color color;

  /// Quieter, on the same line.
  final String detail;

  static const Color waitingColor = AppTheme.softAmber;

  static Color _colorOf(AniXThread thread) => switch (thread.publication) {
    AniXPublication.waiting => waitingColor,
    AniXPublication.refused => AppTheme.softRed,
    AniXPublication.published => colorOf(thread.progress),
  };

  static Color colorOf(AniXProgress progress) => switch (progress) {
    AniXProgress.received => AppTheme.textSecondary,
    AniXProgress.planned => AppTheme.softAmber,
    AniXProgress.started => AppTheme.softBlue,
    AniXProgress.done => AppTheme.scoreGreat,
    AniXProgress.declined => AppTheme.softRed,
    AniXProgress.answered => AppTheme.softTeal,
  };

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            width: 7,
            height: 7,
            margin: const EdgeInsets.only(right: 7),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
        TextSpan(text: label),
        if (detail.isNotEmpty)
          TextSpan(
            text: '  $detail',
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: AppTheme.textMuted,
            ),
          ),
      ],
    ),
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: AppTheme.textReading,
    ),
  );
}
