import 'package:anix/domain/models/forum_thread.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_thread_row.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_community_header.dart';
import 'package:flutter/material.dart';

/// The discussions of a title with the newest comments, and the way to the
/// others.
class MediaDetailThreads extends StatelessWidget {
  const MediaDetailThreads({
    super.key,
    required this.threads,
    required this.topGap,
    required this.onOpen,
    required this.onRetry,
    this.error,
    this.onSeeAll,
  });

  final List<ForumThread> threads;
  final double topGap;
  final ValueChanged<ForumThread> onOpen;
  final VoidCallback onRetry;

  /// Why they could not be loaded.
  final Object? error;

  /// Null when these are all there are.
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MediaDetailCommunityHeader(
        title: context.l10n.discussions,
        topGap: topGap,
        onSeeAll: onSeeAll,
      ),
      if (error case final error?)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: InlineErrorBanner(error: error, onRetry: onRetry),
        ),
      for (final (index, thread) in threads.indexed) ...[
        if (index > 0) const Divider(height: 1, color: AppTheme.borderSubtle),
        ForumThreadRow(thread: thread, onTap: () => onOpen(thread)),
      ],
    ],
  );
}
