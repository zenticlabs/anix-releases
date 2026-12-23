import 'dart:async';
import 'dart:math' as math;

import 'package:anix/domain/models/series_group.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_card_shared.dart';
import 'package:anix/ui/features/my_list/views/widgets/series_flight_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A series as a box set: the first cover, and the other seasons as spines
/// beside it. A finger sliding over them opens one at a time, with its own
/// name and score; a while after, the card is the series again.
class SeriesCard extends StatefulWidget {
  const SeriesCard({super.key, required this.group, required this.onTap});

  final SeriesGroup group;
  final VoidCallback onTap;

  @override
  State<SeriesCard> createState() => _SeriesCardState();
}

class _SeriesCardState extends State<SeriesCard> {
  static const _gap = 2.0;

  /// Covers shown at once, the open one included: more would leave it too
  /// narrow, and the card says how many there are.
  static const _maxCovers = 4;

  /// How wide each spine is, by how many there are.
  static const _spineWidths = {1: 16.0, 2: 13.0, 3: 11.0};
  static const _staysOpen = Duration(seconds: 3);

  int? _open;
  Timer? _closing;

  List<SeriesPart> get _parts => widget.group.completed;

  @override
  void didUpdateWidget(SeriesCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((_open ?? 0) >= _parts.length) _open = null;
  }

  @override
  void dispose() {
    _closing?.cancel();
    super.dispose();
  }

  void _slideTo(double x, double width) {
    _closing?.cancel();
    final index = (x / width * _parts.length).floor().clamp(
      0,
      _parts.length - 1,
    );
    if (index == _open) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _open = index);
  }

  void _letGo() {
    _closing?.cancel();
    _closing = Timer(_staysOpen, () {
      if (mounted) setState(() => _open = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final group = widget.group;
    final open = _open == null ? null : _parts[_open!];
    return SeriesCardFrame(
      covers: _covers(context),
      title: open == null
          ? group.title.userPreferred
          : seriesPartName(l10n, open),
      score: open == null ? group.score : open.entry!.score,
      genres: (open ?? _parts.first).media.genres,
      meta: open == null
          ? seriesCardMeta(l10n, group)
          : seriesPartMeta(l10n, open.media),
      finished: open?.entry ?? group.lastFinished,
      onTap: widget.onTap,
    );
  }

  Widget _covers(BuildContext context) {
    final count = math.min(_parts.length, _maxCovers);
    final wide = _open ?? 0;
    // The covers shown move along with the open one.
    final start = (wide - count + 2).clamp(0, _parts.length - count);
    final spineWidth = _spineWidths[count - 1]!;
    const width = SeriesCardFrame.coversWidth;
    final coverWidth = width - (count - 1) * (spineWidth + _gap);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (d) => _slideTo(d.localPosition.dx, width),
      onHorizontalDragUpdate: (d) => _slideTo(d.localPosition.dx, width),
      onHorizontalDragEnd: (_) => _letGo(),
      onHorizontalDragCancel: _letGo,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = start; i < start + count; i++) ...[
            if (i > start) const SizedBox(width: _gap),
            AnimatedContainer(
              key: ValueKey(_parts[i].media.id),
              duration: AppMotion.of(context, AppMotion.pill),
              curve: Curves.easeOutCubic,
              width: i == wide ? coverWidth : spineWidth,
              child: SeriesSpot(
                id: _parts[i].media.id,
                child: _Cover(part: _parts[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The middle of a cover kept at its full width, as a book's spine shows it.
class _Cover extends StatelessWidget {
  const _Cover({required this.part});

  final SeriesPart part;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: Stack(
      children: [
        Positioned.fill(
          child: MediaCover(
            imageUrl: part.media.bestCover,
            coverColorHex: part.media.coverColorHex,
            borderRadius: 0,
          ),
        ),
      ],
    ),
  );
}
