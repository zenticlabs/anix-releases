import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The inline "Escrever um status..." card (needs at least 5 characters).
class FeedStatusComposer extends StatelessWidget {
  const FeedStatusComposer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isPosting,
    required this.onCancel,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isPosting;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: !isPosting,
            minLines: 2,
            maxLines: 4,
            scrollPadding: const EdgeInsets.only(bottom: 120),
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: context.l10n.statusHint,
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, val, _) {
              final len = val.text.trim().length;
              final canPost = len >= 5 && !isPosting;
              return Row(
                children: [
                  if (len > 0 && len < 5)
                    Text(
                      context.l10n.statusMinLength,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  const Spacer(),
                  TextButton(
                    onPressed: isPosting ? null : onCancel,
                    child: Text(context.l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: canPost ? onSubmit : null,
                    icon: isPosting
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(AppIcons.send, size: 16),
                    label: Text(context.l10n.publish),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
