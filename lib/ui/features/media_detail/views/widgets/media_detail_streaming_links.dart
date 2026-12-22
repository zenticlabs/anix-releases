import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_link.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The official places to watch or read the title, as pills that open them.
class MediaDetailStreamingLinks extends StatefulWidget {
  const MediaDetailStreamingLinks({
    super.key,
    required this.media,
    required this.accent,
    required this.onOpenUrl,
  });

  final Media media;
  final Color accent;
  final ValueChanged<String> onOpenUrl;

  @override
  State<MediaDetailStreamingLinks> createState() =>
      _MediaDetailStreamingLinksState();
}

class _MediaDetailStreamingLinksState extends State<MediaDetailStreamingLinks> {
  static const int _collapsedCount = 6;

  bool _showsAll = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final links = MediaLink.sortedFor(
      widget.media.streamingLinks,
      Localizations.localeOf(context).languageCode,
    );
    // One hidden pill would take the room of the button that shows it.
    final canCollapse = links.length > _collapsedCount + 1;
    final shown = canCollapse && !_showsAll
        ? links.take(_collapsedCount)
        : links;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        MediaDetailSectionTitle(
          widget.media.type == MediaType.anime
              ? l10n.whereToWatch
              : l10n.whereToRead,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final link in shown)
              _LinkPill(link: link, onTap: () => widget.onOpenUrl(link.url)),
          ],
        ),
        if (canCollapse)
          TextButton(
            onPressed: () => setState(() => _showsAll = !_showsAll),
            style: TextButton.styleFrom(
              foregroundColor: widget.accent,
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 44),
            ),
            child: Text(
              _showsAll ? l10n.seeLess : '${l10n.seeAll} (${links.length})',
            ),
          )
        else
          const SizedBox(height: 10),
        Text(
          l10n.linksAvailabilityNote,
          style: const TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}

class _LinkPill extends StatelessWidget {
  const _LinkPill({required this.link, required this.onTap});

  final MediaLink link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = [?link.note, ?link.languageLabel(context.l10n)].join(' · ');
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
              padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SiteMark(link: link),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          link.site,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        if (detail.isNotEmpty)
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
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
