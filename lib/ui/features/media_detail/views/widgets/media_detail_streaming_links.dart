import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_link.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/features/media_detail/views/media_detail_widgets.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The official places to watch or read the title, in one row of pills that
/// open them.
class MediaDetailStreamingLinks extends StatelessWidget {
  const MediaDetailStreamingLinks({
    super.key,
    required this.media,
    required this.onOpenUrl,
  });

  final Media media;
  final ValueChanged<String> onOpenUrl;

  static const _inset = EdgeInsets.symmetric(horizontal: mediaDetailInset);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final links = MediaLink.sortedFor(
      media.streamingLinks,
      Localizations.localeOf(context).languageCode,
    );
    final perSite = <String, int>{};
    for (final link in links) {
      perSite[link.site] = (perSite[link.site] ?? 0) + 1;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: _inset,
          child: MediaDetailSectionHeader(
            title: media.type == MediaType.anime
                ? l10n.whereToWatch
                : l10n.whereToRead,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: _inset,
          child: Row(
            spacing: 8,
            children: [
              for (final link in links)
                _LinkPill(
                  link: link,
                  tellsApart: perSite[link.site]! > 1,
                  onTap: () => onOpenUrl(link.url),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinkPill extends StatelessWidget {
  const _LinkPill({
    required this.link,
    required this.tellsApart,
    required this.onTap,
  });

  final MediaLink link;

  /// Whether the same service has other links: its name isn't enough.
  final bool tellsApart;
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

  @override
  Widget build(BuildContext context) {
    final detail = tellsApart ? _detail(context) : '';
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
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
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
