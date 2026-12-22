import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// Small pieces shared by the MAL import sheet and its sections.
class ImportMalStatBadge extends StatelessWidget {
  const ImportMalStatBadge({
    super.key,
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
          fontFeatures: AppTheme.tabularFigures,
        ),
      ),
    );
  }
}

class ImportMalErrorBanner extends StatelessWidget {
  const ImportMalErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: scheme.error.withValues(alpha: 0.35)),
      ),
      child: Text(
        message,
        style: TextStyle(fontSize: 12.5, color: scheme.error),
      ),
    );
  }
}

/// Small muted heading over a group of the sheet (like Settings sections).
class ImportMalSectionLabel extends StatelessWidget {
  const ImportMalSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text.toUpperCase(),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppTheme.textMuted,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
        ],
      ),
    );
  }
}

/// Suri recommending the best way to import what was loaded.
class ImportMalSuriTip extends StatelessWidget {
  const ImportMalSuriTip({
    super.key,
    required this.pose,
    required this.message,
  });

  final SuriPose pose;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SuriIllustration(pose: pose, size: 76),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
