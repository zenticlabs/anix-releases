import 'dart:math' as math;

import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/highlight_lockup.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/top_picture.dart';
import 'package:anix/ui/features/my_list/views/widgets/entry_card_shared.dart';
import 'package:flutter/material.dart';

/// The highlight's place when nothing being watched can be continued: Suri's
/// planned [suggestions] one at a time, a swipe away from each other as on
/// Explore, then a last page with the whole planned list ([onOpenPlanned]).
/// Page dots below.
class MyListSuggestionPager extends StatefulWidget {
  const MyListSuggestionPager({
    super.key,
    required this.suggestions,
    required this.plannedCount,
    required this.highlightFor,
    required this.onOpenPlanned,
    required this.page,
  });

  final List<MediaListEntry> suggestions;

  /// Planned titles that can be started, on the last page.
  final int plannedCount;

  /// The highlight of one suggestion.
  final Widget Function(MediaListEntry entry) highlightFor;
  final VoidCallback onOpenPlanned;

  /// Follows the page shown, for the picture behind it.
  final ValueNotifier<int> page;

  /// The tab's top picture under the pager: the suggestion shown (the last
  /// one under the last page).
  static Widget picture(
    List<MediaListEntry> suggestions,
    ValueNotifier<int> page,
    bool quiet,
  ) => ValueListenableBuilder<int>(
    valueListenable: page,
    builder: (context, index, _) {
      final media =
          (suggestions.elementAtOrNull(index) ?? suggestions.last).media;
      return TopPicture(
        url: media.bannerImage ?? media.bestCover,
        quiet: quiet,
      );
    },
  );

  @override
  State<MyListSuggestionPager> createState() => _MyListSuggestionPagerState();
}

class _MyListSuggestionPagerState extends State<MyListSuggestionPager> {
  late final _pages = PageController(initialPage: widget.page.value);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = widget.suggestions;
    final count = suggestions.length + 1;
    final scheme = Theme.of(context).colorScheme;
    // A label, three lines of title and two of facts.
    final height = math.max(
      HighlightLockup.height,
      MediaQuery.textScalerOf(context).scale(168) + HighlightLockup.bottomGap,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _pages,
            onPageChanged: (page) => widget.page.value = page,
            itemCount: count,
            itemBuilder: (context, index) => Align(
              alignment: Alignment.bottomCenter,
              child: index < suggestions.length
                  ? widget.highlightFor(suggestions[index])
                  : _AllPlanned(
                      suggestions: suggestions,
                      plannedCount: widget.plannedCount,
                      onOpen: widget.onOpenPlanned,
                    ),
            ),
          ),
        ),
        ValueListenableBuilder<int>(
          valueListenable: widget.page,
          builder: (context, page, _) => Row(
            children: [
              for (var i = 0; i < count; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.only(right: 6),
                  width: i == page ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == page ? scheme.primary : AppTheme.borderSubtle,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// The last page: the suggestions' covers stacked, and the way to the whole
/// planned list.
class _AllPlanned extends StatelessWidget {
  const _AllPlanned({
    required this.suggestions,
    required this.plannedCount,
    required this.onOpen,
  });

  final List<MediaListEntry> suggestions;
  final int plannedCount;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const size = HighlightLockup.coverSize;
    const small = Size(74, 105);
    final shown = suggestions.take(3).toList();
    // Each one back is shifted up and right, and fainter.
    final step = shown.length < 2
        ? Offset.zero
        : Offset(
            (size.width - small.width) / (shown.length - 1),
            (size.height - small.height) / (shown.length - 1),
          );
    return HighlightLockup(
      onTap: onOpen,
      label: l10n.suggestNoneCaught,
      title: l10n.suggestYourPlanned,
      cover: Padding(
        padding: const EdgeInsets.only(bottom: HighlightLockup.bottomGap),
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            children: [
              for (final (i, entry) in shown.indexed.toList().reversed)
                Positioned(
                  left: step.dx * i,
                  top: size.height - small.height - step.dy * i,
                  child: Opacity(
                    opacity: 1 - i * 0.25,
                    child: MediaCover(
                      imageUrl: entry.media.bestCover,
                      coverColorHex: entry.media.coverColorHex,
                      width: small.width,
                      height: small.height,
                      borderRadius: 10,
                      hero: false,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                l10n.suggestReadyCount(plannedCount),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: HighlightGenres.textStyle,
              ),
            ),
            const SizedBox(width: 10),
            EntrySubtleActionButton(
              onTap: onOpen,
              radius: 18,
              minHeight: 36,
              padding: 14,
              child: Text(
                l10n.suggestSeeAllPlanned,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
