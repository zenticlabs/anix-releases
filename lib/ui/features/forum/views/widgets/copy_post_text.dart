import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Whether a post has words to copy, and not only pictures.
bool hasPostText(List<ReviewBlock> blocks) => _postText(blocks).isNotEmpty;

/// Puts the words of a post on the clipboard and says so.
Future<void> copyPostText(
  BuildContext context,
  List<ReviewBlock> blocks,
) async {
  await Clipboard.setData(ClipboardData(text: _postText(blocks)));
  if (context.mounted) showAppSnackBar(context, context.l10n.textCopied);
}

String _postText(List<ReviewBlock> blocks) => [
  for (final block in blocks)
    [
      if (block.marker case final marker? when marker.isNotEmpty) '$marker ',
      for (final span in block.spans) span.text,
    ].join().trim(),
].where((text) => text.isNotEmpty).join('\n\n');
