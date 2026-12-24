import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:flutter/material.dart';

/// Synopsis that expands on tap.
class MediaDetailSynopsis extends StatefulWidget {
  const MediaDetailSynopsis({
    super.key,
    required this.text,
    required this.accent,
  });

  final String text;
  final Color accent;

  @override
  State<MediaDetailSynopsis> createState() => _MediaDetailSynopsisState();
}

class _MediaDetailSynopsisState extends State<MediaDetailSynopsis> {
  bool _expanded = false;

  static const int _lines = 4;
  static const TextStyle _style = TextStyle(
    fontSize: 13.5,
    height: 1.5,
    color: AppTheme.textSecondary,
  );

  bool _isLong(double maxWidth) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: DefaultTextStyle.of(context).style.merge(_style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: _lines,
    )..layout(maxWidth: maxWidth);
    final isLong = painter.didExceedMaxLines;
    painter.dispose();
    return isLong;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        MediaDetailSectionTitle(context.l10n.synopsis),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) => _isLong(constraints.maxWidth)
              ? GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.text,
                        maxLines: _expanded ? null : _lines,
                        overflow: _expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: _style,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          _expanded
                              ? context.l10n.seeLess
                              : context.l10n.readMore,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: widget.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Text(widget.text, style: _style),
        ),
      ],
    );
  }
}
