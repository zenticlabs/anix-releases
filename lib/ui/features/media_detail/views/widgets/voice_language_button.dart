import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/choice_field.dart';
import 'package:flutter/material.dart';

/// The language of the voices shown, which a tap changes. Nothing without
/// voices.
class VoiceLanguageButton extends StatelessWidget {
  const VoiceLanguageButton({
    super.key,
    required this.languages,
    required this.selected,
    required this.onPick,
  });

  final List<String> languages;
  final String? selected;
  final ValueChanged<String> onPick;

  Future<void> _pick(BuildContext context, String current) async {
    final l10n = context.l10n;
    final picked = await showChoiceSheet<String>(
      context,
      title: l10n.voiceLanguage,
      value: current,
      options: [
        for (final language in languages)
          (value: language, label: apiLanguageLabel(l10n, language)),
      ],
    );
    if (picked != null) onPick(picked);
  }

  @override
  Widget build(BuildContext context) {
    final current = selected;
    if (current == null) return const SizedBox.shrink();
    return Tooltip(
      message: context.l10n.voiceLanguage,
      child: TextButton.icon(
        onPressed: languages.length < 2 ? null : () => _pick(context, current),
        style: TextButton.styleFrom(
          backgroundColor: AppTheme.surfaceElevated,
          foregroundColor: AppTheme.textPrimary,
          disabledForegroundColor: AppTheme.textSecondary,
          minimumSize: const Size(44, 36),
          padding: const EdgeInsets.symmetric(horizontal: 13),
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: const StadiumBorder(),
        ),
        icon: const Icon(AppIcons.language, size: 16),
        label: Text(
          apiLanguageLabel(context.l10n, current),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
