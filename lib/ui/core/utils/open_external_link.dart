import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [rawUrl] in the browser; shows an error snackbar and returns false
/// when the link is invalid or nothing could open it.
Future<bool> openExternalLink(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null || !uri.hasScheme) {
    showAppSnackBar(
      context,
      context.l10n.invalidLink,
      type: AppSnackBarType.error,
    );
    return false;
  }
  var ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    showAppSnackBar(
      context,
      context.l10n.couldNotOpenBrowser,
      type: AppSnackBarType.error,
    );
  }
  return ok;
}
