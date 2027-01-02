import 'package:anix/ui/core/l10n/media_info_labels.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_section_header.dart';
import 'package:flutter/material.dart';

/// The title's plain facts, straight on the page and two by two: an icon, the
/// value and, under it, what it is.
class MediaDetailFacts extends StatelessWidget {
  const MediaDetailFacts({
    super.key,
    required this.title,
    required this.facts,
    this.links = const {},
  });

  final String title;
  final List<MediaFact> facts;

  /// Where some of them lead.
  final Map<MediaFactKind, VoidCallback> links;

  /// Names and dates are long: one to a row.
  static bool _isWide(MediaFactKind kind) => switch (kind) {
    MediaFactKind.name || MediaFactKind.dates => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final isLargeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final rows = <List<MediaFact>>[];
    var isOpen = false;
    for (final fact in facts) {
      final isAlone = isLargeText || _isWide(fact.kind);
      if (isOpen && !isAlone) {
        rows.last.add(fact);
        isOpen = false;
      } else {
        rows.add([fact]);
        isOpen = !isAlone;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MediaDetailSectionHeader(title: title),
        for (final row in rows)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final fact in row)
                Expanded(
                  child: _Fact(fact: fact, onTap: links[fact.kind]),
                ),
              if (row.length == 1 && !isLargeText && !_isWide(row.single.kind))
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.fact, required this.onTap});

  final MediaFact fact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  Icon(
                    switch (fact.kind) {
                      MediaFactKind.status => AppIcons.checkCircleOutline,
                      MediaFactKind.length => AppIcons.playCircle,
                      MediaFactKind.volumes => AppIcons.manga,
                      MediaFactKind.studio => AppIcons.studio,
                      MediaFactKind.source => AppIcons.lightNovel,
                      MediaFactKind.dates => AppIcons.calendar,
                      MediaFactKind.name => AppIcons.language,
                    },
                    size: 21,
                    color: accent,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fact.value,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.3,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          fact.label,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.35,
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
