import 'package:anix/core/theme/app_accent_preset.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_score_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 2x2 grid for choosing the app's color accent preset, safe at large text scales.
class AccentPresetSelectorGrid extends StatelessWidget {
  const AccentPresetSelectorGrid({
    super.key,
    required this.selectedPreset,
    required this.onSelectPreset,
  });

  final AppAccentPreset selectedPreset;
  final ValueChanged<AppAccentPreset> onSelectPreset;

  @override
  Widget build(BuildContext context) {
    const presets = AppAccentPreset.values;
    final rows = <Widget>[];
    for (var i = 0; i < presets.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _AccentPresetTile(
                  preset: presets[i],
                  selected: selectedPreset == presets[i],
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectPreset(presets[i]);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: i + 1 < presets.length
                    ? _AccentPresetTile(
                        preset: presets[i + 1],
                        selected: selectedPreset == presets[i + 1],
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onSelectPreset(presets[i + 1]);
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _AccentPresetTile extends StatelessWidget {
  const _AccentPresetTile({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final AppAccentPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.surfaceCard : AppTheme.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? preset.primary : AppTheme.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: preset.primary,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                alignment: Alignment.bottomRight,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: preset.secondary,
                    border: Border.all(
                      color: AppTheme.surfaceElevated,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      preset.label(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      preset.subtitle(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(AppIcons.checkCircle, size: 16, color: preset.primary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Visual 2x2 grid for selecting an [AppScoreStyle] without verbose descriptions.
class ScoreStyleSelectorGrid extends StatelessWidget {
  const ScoreStyleSelectorGrid({
    super.key,
    required this.selectedStyle,
    required this.accentColor,
    required this.onSelectStyle,
  });

  final AppScoreStyle selectedStyle;
  final Color accentColor;
  final ValueChanged<AppScoreStyle> onSelectStyle;

  @override
  Widget build(BuildContext context) {
    const styles = AppScoreStyle.values;
    final rows = <Widget>[];
    for (var i = 0; i < styles.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 8));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ScoreStyleTile(
                  style: styles[i],
                  selected: selectedStyle == styles[i],
                  accentColor: accentColor,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectStyle(styles[i]);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: i + 1 < styles.length
                    ? _ScoreStyleTile(
                        style: styles[i + 1],
                        selected: selectedStyle == styles[i + 1],
                        accentColor: accentColor,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onSelectStyle(styles[i + 1]);
                        },
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

class _ScoreStyleTile extends StatelessWidget {
  const _ScoreStyleTile({
    required this.style,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final AppScoreStyle style;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? accentColor.withValues(alpha: 0.12)
          : AppTheme.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected ? accentColor : AppTheme.borderSubtle,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      style.label(context.l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (selected)
                    Icon(AppIcons.checkCircle, size: 17, color: accentColor)
                  else
                    Container(
                      width: 17,
                      height: 17,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.borderSubtle,
                          width: 1.5,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppTheme.amoledBlack,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.07),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppScoreBadge(
                        score100: 92,
                        displayText: '9.2',
                        slashDenominator: '/10',
                        styleOverride: style,
                        emphasizeMinimal: true,
                      ),
                      const SizedBox(width: 10),
                      AppScoreBadge(
                        score100: 74,
                        displayText: '7.4',
                        slashDenominator: '/10',
                        styleOverride: style,
                        emphasizeMinimal: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
