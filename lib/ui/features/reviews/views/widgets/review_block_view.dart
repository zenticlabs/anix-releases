import 'package:anix/domain/utils/review_text.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_image.dart';
import 'package:anix/ui/features/reviews/views/widgets/post_video.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// One block of a review's text, or of the one about a character. Spoilers
/// stay covered until tapped. Pictures and videos sit on servers the app
/// doesn't know: they are links, unless [onOpenImage] lets them show.
class ReviewBlockView extends StatefulWidget {
  const ReviewBlockView({
    super.key,
    required this.block,
    required this.revealed,
    required this.onReveal,
    required this.onOpenUrl,
    this.fontSize = 16,
    this.color,
    this.onOpenImage,
    this.isFirst = false,
    this.isLast = false,
  });

  final ReviewBlock block;

  /// The spoilers ([ReviewSpan.spoiler]) already shown.
  final Set<int> revealed;
  final ValueChanged<int> onReveal;
  final ValueChanged<String> onOpenUrl;
  final double fontSize;

  /// Of all the text, links too, on a colored card.
  final Color? color;

  /// Opens a picture by itself. With it, pictures and videos show in place.
  final ValueChanged<String>? onOpenImage;

  /// No room above it, or below: for a short text between other parts.
  final bool isFirst;
  final bool isLast;

  @override
  State<ReviewBlockView> createState() => _ReviewBlockViewState();
}

class _ReviewBlockViewState extends State<ReviewBlockView> {
  final List<TapGestureRecognizer> _recognizers = [];

  void _disposeRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  TapGestureRecognizer _onTap(VoidCallback action) {
    final recognizer = TapGestureRecognizer()..onTap = action;
    _recognizers.add(recognizer);
    return recognizer;
  }

  bool _showsInPlace(ReviewSpan span) {
    final spoiler = span.spoiler;
    return widget.onOpenImage != null &&
        span.media != null &&
        (span.link ?? '').startsWith('https://') &&
        (spoiler == null || widget.revealed.contains(spoiler));
  }

  /// The block with its pictures and videos between the text around them;
  /// those next to each other share a line when they fit.
  Widget _withMedia(Widget Function(List<ReviewSpan> spans) text) {
    final runs = <List<ReviewSpan>>[];
    for (final span in widget.block.spans) {
      // The line breaks between pictures are not worth a line of text.
      final joins =
          runs.isNotEmpty &&
          (_showsInPlace(runs.last.first) == _showsInPlace(span) ||
              span.media == null && span.text.trim().isEmpty);
      joins ? runs.last.add(span) : runs.add([span]);
    }
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final run in runs)
            if (!_showsInPlace(run.first))
              text([
                ...run.take(run.length - 1),
                // The picture after it starts its own line anyway.
                run.last.withText(run.last.text.trimRight()),
              ])
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Wrap(
                  alignment: widget.block.isCentered
                      ? WrapAlignment.center
                      : WrapAlignment.start,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final span in run)
                      if (span.link case final url? when span.media != null)
                        span.media == ReviewMedia.video
                            ? PostVideo(url: url, onOpenUrl: widget.onOpenUrl)
                            : PostImage(
                                url: url,
                                width: span.mediaWidth,
                                maxWidth: constraints.maxWidth,
                                onOpen: () => widget.onOpenImage!(url),
                                onOpenUrl: widget.onOpenUrl,
                              ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  List<InlineSpan> _spans(BuildContext context, List<ReviewSpan> spans) {
    final l10n = context.l10n;
    final accent = Theme.of(context).colorScheme.primary;
    final result = <InlineSpan>[];
    int? covered;
    var afterMedia = false;
    for (final span in spans) {
      final spoiler = span.spoiler;
      if (spoiler != null && !widget.revealed.contains(spoiler)) {
        // One label for the whole passage, however it is styled inside.
        if (covered == spoiler) continue;
        covered = spoiler;
        result.add(
          TextSpan(
            text: '\u00A0${l10n.reviewSpoiler}\u00A0',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              backgroundColor: AppTheme.surfaceCard,
              fontWeight: FontWeight.w600,
            ),
            recognizer: _onTap(() => widget.onReveal(spoiler)),
          ),
        );
        continue;
      }
      covered = null;
      final link = span.link;
      final media = span.media;
      final text = switch (media) {
        ReviewMedia.image => l10n.reviewImage,
        ReviewMedia.video => l10n.reviewVideo,
        null => span.text,
      };
      result.add(
        TextSpan(
          text: media != null && afterMedia ? '  $text' : text,
          style: TextStyle(
            fontWeight: span.bold || media != null ? FontWeight.w700 : null,
            fontStyle: span.italic ? FontStyle.italic : null,
            decoration: span.struck
                ? TextDecoration.lineThrough
                : link != null && widget.color != null
                ? TextDecoration.underline
                : null,
            // Bold words stand out by being brighter too.
            color: widget.color != null
                ? null
                : link != null
                ? accent
                : span.bold
                ? AppTheme.textPrimary
                : null,
          ),
          recognizer: link == null
              ? null
              : _onTap(() => widget.onOpenUrl(link)),
        ),
      );
      afterMedia = media != null;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final block = widget.block;
    if (block.kind == ReviewBlockKind.rule) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Divider(height: 1, color: AppTheme.borderSubtle),
      );
    }
    final isHeading = block.kind == ReviewBlockKind.heading;
    Widget textOf(List<ReviewSpan> spans) => Text.rich(
      TextSpan(children: _spans(context, spans)),
      textAlign: block.isCentered ? TextAlign.center : TextAlign.start,
      style: isHeading
          ? AppTheme.subSectionTitleStyle.copyWith(height: 1.35)
          : TextStyle(
              fontSize: widget.fontSize,
              height: 1.65,
              letterSpacing: 0,
              fontWeight: widget.color == null ? null : FontWeight.w600,
              color:
                  widget.color ??
                  (block.kind == ReviewBlockKind.quote
                      ? AppTheme.textSecondary
                      : AppTheme.textReading),
            ),
    );
    final text = block.spans.any(_showsInPlace)
        ? _withMedia(textOf)
        : textOf(block.spans);
    final marker = block.marker;
    return Padding(
      padding: EdgeInsets.only(
        top: widget.isFirst ? 0 : (isHeading ? 22 : 9),
        bottom: widget.isLast ? 0 : 9,
      ),
      child: SizedBox(
        width: double.infinity,
        child: switch (block.kind) {
          ReviewBlockKind.quote => DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: AppTheme.borderSubtle, width: 3),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: text,
            ),
          ),
          ReviewBlockKind.listItem => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 22),
                child: Text(
                  marker ?? '',
                  style: TextStyle(
                    fontSize: widget.fontSize,
                    height: 1.65,
                    color: AppTheme.textSecondary,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(child: text),
            ],
          ),
          _ => text,
        },
      ),
    );
  }
}
