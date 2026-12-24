import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:flutter/material.dart';

/// For what AniList only takes on its site: says how it is done there
/// ([explanation]) and, after a yes, opens [url]. Returns whether it opened.
Future<bool> continueOnSite(
  BuildContext context, {
  required String title,
  required String explanation,
  required String url,
}) async {
  final l10n = context.l10n;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(explanation),
      scrollable: true,
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.continueOnSite),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;
  return openExternalLink(context, url);
}
