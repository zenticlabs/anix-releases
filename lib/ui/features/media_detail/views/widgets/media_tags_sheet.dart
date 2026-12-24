import 'package:anix/domain/models/media_standing.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_pill.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_tags.dart';
import 'package:flutter/material.dart';

/// Every genre and tag of a title. Those that give the story away wait at
/// the end for a tap of their own.
Future<void> showMediaTagsSheet(
  BuildContext context, {
  required String title,
  required List<String> genres,
  required List<MediaTag> tags,
  required Color accent,
  required OpenTheme onOpen,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (sheet) => _MediaTagsSheet(
    title: title,
    genres: genres,
    tags: tags,
    accent: accent,
    onOpen: (kind, name) {
      Navigator.of(sheet).pop();
      onOpen(kind, name);
    },
  ),
);

class _MediaTagsSheet extends StatefulWidget {
  const _MediaTagsSheet({
    required this.title,
    required this.genres,
    required this.tags,
    required this.accent,
    required this.onOpen,
  });

  final String title;
  final List<String> genres;
  final List<MediaTag> tags;
  final Color accent;
  final OpenTheme onOpen;

  @override
  State<_MediaTagsSheet> createState() => _MediaTagsSheetState();
}

class _MediaTagsSheetState extends State<_MediaTagsSheet> {
  bool _showsSpoilers = false;

  Widget _pills({
    List<String> genres = const [],
    Iterable<MediaTag> tags = const [],
  }) => Wrap(
    spacing: MediaDetailPill.spacing,
    children: mediaThemePills(
      genres: genres,
      tags: tags,
      accent: widget.accent,
      onOpen: widget.onOpen,
      // Lighter than on the page: the sheet itself is.
      color: AppTheme.borderSubtle,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spoilers = widget.tags.where((tag) => tag.isSpoiler).toList();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            const SheetDragHandle(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _pills(
                      genres: widget.genres,
                      tags: widget.tags.where((tag) => !tag.isSpoiler),
                    ),
                    if (spoilers.isNotEmpty)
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
                        const SizedBox(height: 6),
                        _pills(tags: spoilers),
                      ] else
                        TextButton(
                          onPressed: () =>
                              setState(() => _showsSpoilers = true),
                          style: TextButton.styleFrom(
                            foregroundColor: widget.accent,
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
        ),
      ),
    );
  }
}
