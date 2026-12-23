import 'dart:async';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:flutter/material.dart';

/// What someone wrote in an activity or an answer to one: links open, and
/// spoilers stay covered until tapped. Pictures and videos show in place,
/// except on the Play Store build, where they are links.
class PostText extends StatefulWidget {
  const PostText({
    super.key,
    required this.html,
    this.fontSize = 14,
    this.showsMedia = !AppConfig.isPlayStore,
  });

  final String html;
  final double fontSize;
  final bool showsMedia;

  @override
  State<PostText> createState() => _PostTextState();
}

class _PostTextState extends State<PostText> {
  final Set<int> _revealed = {};
  late List<ReviewBlock> _blocks = parseReviewHtml(widget.html);

  @override
  void didUpdateWidget(PostText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.html != widget.html) {
      _blocks = parseReviewHtml(widget.html);
      _revealed.clear();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final block in _blocks)
        ReviewBlockView(
          block: block,
          fontSize: widget.fontSize,
          revealed: _revealed,
          onReveal: (spoiler) => setState(() => _revealed.add(spoiler)),
          onOpenUrl: (url) => unawaited(LinkRoutes.open(context, url)),
          onOpenImage: widget.showsMedia
              ? (url) => unawaited(AppRoutes.postImage(context, url))
              : null,
        ),
    ],
  );
}
