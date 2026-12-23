import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/pill_rows.dart';
import 'package:anix/ui/features/discover/view_models/discover_browse_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// The title's genres, tinted with the cover [accent], and its themes with
/// how well each fits it: two rows of them, or all; each
/// opens the other titles that have it. Those that give the story
/// away wait for a tap of their own.
class MediaDetailTags extends StatefulWidget {
  const MediaDetailTags({
    super.key,
    required this.genres,
    required this.tags,
    required this.accent,
    required this.onOpen,
  });

  final List<String> genres;
  final List<MediaTag> tags;
  final Color accent;

  /// A genre or a tag was tapped.
  final void Function(DiscoverBrowseKind kind, String name) onOpen;

  @override
  State<MediaDetailTags> createState() => _MediaDetailTagsState();
}

class _MediaDetailTagsState extends State<MediaDetailTags> {
  static const int _shortRows = 2;
  static const double _spacing = 8;

  bool _expanded = false;
  bool _showsSpoilers = false;

  Widget _wrap(Iterable<Widget> pills) =>
      Wrap(spacing: _spacing, children: [...pills]);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final genres = widget.genres;
    final tags = widget.tags;
    final genreFill = Color.alphaBlend(
      widget.accent.withValues(alpha: 0.16),
      AppTheme.surfaceElevated,
    );
    _Pill tagPill(MediaTag tag) => _Pill(
      label: tag.name,
      note: '${tag.rank}%',
      fill: AppTheme.surfaceElevated,
      onTap: () => widget.onOpen(DiscoverBrowseKind.tag, tag.name),
    );
    final spoilers = [
      for (final tag in tags)
        if (tag.isSpoiler) tagPill(tag),
    ];
    final pills = [
      for (final genre in genres)
        _Pill(
          label: genre,
          fill: genreFill,
          onTap: () => widget.onOpen(DiscoverBrowseKind.genre, genre),
        ),
      for (final tag in tags)
        if (!tag.isSpoiler) tagPill(tag),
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
              title: tags.isEmpty
                  ? l10n.genres
                  : genres.isEmpty
                  ? l10n.mediaTags
                  : l10n.mediaGenresAndTags,
              total: genres.length + tags.length,
              expanded: _expanded,
              onToggle: short < pills.length || spoilers.isNotEmpty
                  ? () => setState(() {
                      _expanded = !_expanded;
                      _showsSpoilers = false;
                    })
                  : null,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _wrap(pills.take(_expanded ? pills.length : short)),
                    if (_expanded && spoilers.isNotEmpty)
                      if (_showsSpoilers) ...[
                        const SizedBox(height: 14),
                        Text(
                          l10n.mediaTagSpoilersTitle,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _wrap(spoilers),
                      ] else
                        TextButton(
                          onPressed: () =>
                              setState(() => _showsSpoilers = true),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            padding: const EdgeInsets.only(right: 12),
                          ),
                          child: Text(l10n.mediaTagSpoilers(spoilers.length)),
                        ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.fill,
    required this.onTap,
    this.note,
  });

  static const double _sidePadding = 12;

  final String label;
  final String? note;
  final Color fill;
  final VoidCallback onTap;

  TextSpan get _text => TextSpan(
    text: label,
    style: const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: AppTheme.textPrimary,
    ),
    children: [
      if (note != null)
        TextSpan(
          text: '  $note',
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
    ],
  );

  double widthIn(BuildContext context) =>
      spanWidth(context, _text) + 2 * _sidePadding;

  @override
  Widget build(BuildContext context) {
    // The pill is 34 px tall; the space between rows answers to taps too.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      excludeFromSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Material(
            color: fill,
            borderRadius: BorderRadius.circular(999),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: _sidePadding,
                  vertical: 8,
                ),
                child: Text.rich(_text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
