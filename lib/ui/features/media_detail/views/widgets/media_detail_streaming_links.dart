import 'dart:math' as math;

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_link.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The official places to watch or read the title, as pills that open them.
class MediaDetailStreamingLinks extends StatefulWidget {
  const MediaDetailStreamingLinks({
    super.key,
    required this.media,
    required this.onOpenUrl,
  });

  final Media media;
  final ValueChanged<String> onOpenUrl;

  @override
  State<MediaDetailStreamingLinks> createState() =>
      _MediaDetailStreamingLinksState();
}

class _MediaDetailStreamingLinksState extends State<MediaDetailStreamingLinks> {
  static const int _shortRows = 2;
  static const double _spacing = 8;

  bool _showsAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pills = [
      for (final link in MediaLink.sortedFor(
        widget.media.streamingLinks,
        Localizations.localeOf(context).languageCode,
      ))
        _LinkPill(link: link, onTap: () => widget.onOpenUrl(link.url)),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final short = countInRows(
          pills.map((pill) => pill.widthIn(context)),
          maxWidth: constraints.maxWidth,
          rows: _shortRows,
          spacing: _spacing,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MediaDetailSectionHeader(
              title: widget.media.type == MediaType.anime
                  ? l10n.whereToWatch
                  : l10n.whereToRead,
              total: pills.length,
              expanded: _showsAll,
              onToggle: short < pills.length
                  ? () => setState(() => _showsAll = !_showsAll)
                  : null,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: _spacing,
                  runSpacing: 8,
                  children: [...pills.take(_showsAll ? pills.length : short)],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.linksAvailabilityNote,
              style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
            ),
          ],
        );
      },
    );
  }
}

class _LinkPill extends StatelessWidget {
  const _LinkPill({required this.link, required this.onTap});

  final MediaLink link;
  final VoidCallback onTap;

  static const _padding = EdgeInsets.fromLTRB(8, 6, 14, 6);
  static const double _gap = 10;
  static const _nameStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
  );
  static const _detailStyle = TextStyle(
    fontSize: 11,
    color: AppTheme.textSecondary,
  );

  String _detail(BuildContext context) =>
      [?link.note, ?link.languageLabel(context.l10n)].join(' · ');

  double widthIn(BuildContext context) =>
      _padding.horizontal +
      _SiteMark._size +
      _gap +
      math.max(
        spanWidth(context, TextSpan(text: link.site, style: _nameStyle)),
        spanWidth(
          context,
          TextSpan(text: _detail(context), style: _detailStyle),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final detail = _detail(context);
    return Semantics(
      link: true,
      child: Material(
        color: AppTheme.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: _padding,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SiteMark(link: link),
                  const SizedBox(width: _gap),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          link.site,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _nameStyle,
                        ),
                        if (detail.isNotEmpty)
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _detailStyle,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The site's white mark on its own color.
class _SiteMark extends StatelessWidget {
  const _SiteMark({required this.link});

  static const double _size = 32;
  static const double _iconSize = 20;

  final MediaLink link;

  @override
  Widget build(BuildContext context) {
    final color =
        DynamicColorUtils.parseHex(link.colorHex) ?? AppTheme.surfaceCard;
    final fallback = Icon(
      AppIcons.play,
      size: 16,
      color: DynamicColorUtils.contrastText(color),
    );
    final iconUrl = link.iconUrl;
    return Container(
      width: _size,
      height: _size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(9),
      ),
      child: iconUrl == null
          ? fallback
          : CachedNetworkImage(
              imageUrl: iconUrl,
              width: _iconSize,
              height: _iconSize,
              memCacheWidth: 64,
              fit: BoxFit.contain,
              errorWidget: (_, _, _) => fallback,
            ),
    );
  }
}
