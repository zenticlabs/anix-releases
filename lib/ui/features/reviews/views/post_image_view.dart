import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A picture of someone's post by itself, to look at closely.
class PostImageView extends StatelessWidget {
  const PostImageView({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.amoledBlack,
    appBar: AppBar(
      backgroundColor: AppTheme.amoledBlack,
      actions: [
        IconButton(
          onPressed: () => unawaited(openExternalLink(context, url)),
          icon: const Icon(AppIcons.openExternal),
          tooltip: context.l10n.openInBrowser,
        ),
      ],
    ),
    body: SafeArea(
      child: InteractiveViewer(
        maxScale: 6,
        child: SizedBox.expand(
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            // Sharp when zoomed in, without decoding a huge file whole.
            memCacheWidth: 2160,
            progressIndicatorBuilder: (_, _, _) =>
                const Center(child: CircularProgressIndicator()),
            errorWidget: (_, _, _) => const Icon(
              AppIcons.brokenImage,
              size: 40,
              color: AppTheme.textMuted,
            ),
          ),
        ),
      ),
    ),
  );
}
