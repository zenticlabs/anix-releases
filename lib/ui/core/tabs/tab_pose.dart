import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// How long a change of tabs takes: longer ones tire.
const tabMoveDuration = Duration(milliseconds: 300);

/// Goes a little past the end (8%), then comes back to it.
class _Spring extends Curve {
  const _Spring();

  @override
  double transformInternal(double t) =>
      1 - math.exp(-4.5 * t) * (math.cos(5.5 * t) + 0.6 * math.sin(5.5 * t));
}

const _spring = _Spring();

enum TabRole { still, entering, leaving }

/// The pieces of a page.
enum TabPartKind { picture, cover, text, header, rest }

/// How a piece is drawn at one moment: how far it is from its place, and how
/// much of it is uncovered ([reveal]), from the side its page comes from.
typedef TabPose = ({double dx, double opacity, double reveal});

const TabPose _still = (dx: 0, opacity: 1, reveal: 1);

/// How much of the new page is seen [now] milliseconds into the change. It
/// blends in whole, over the old one, so that nothing gets darker on the way
/// (that reads as a blink), and early, while it still moves.
double tabBlendAt(double now) =>
    Curves.easeInOut.transform((now / 100).clamp(0, 1));

/// The pose of a piece [now] milliseconds into the change; [side] is where the
/// new page comes from (1 is the right).
///
/// What is in front springs, what is behind stays calm. The new picture is
/// uncovered over the old one and neither moves: a picture that large must not
/// swing nor grow, and one that slides leaves a strip of the old one at its
/// edge. Without [hasOldPicture] (one of the pages is not made of pieces, as
/// while it loads) the old page stays as it is under the new one.
TabPose tabPose(
  TabPartKind kind,
  TabRole role,
  double now, {
  double side = 1,
  bool hasOldPicture = true,
}) {
  final isPicture = kind == TabPartKind.picture;
  final moved = _spring.transform(
    (now / tabMoveDuration.inMilliseconds).clamp(0, 1),
  );
  switch (role) {
    case TabRole.still:
      return _still;
    case TabRole.entering when !isPicture:
      return (dx: side * 64 * (1 - moved), opacity: 1, reveal: 1);
    case TabRole.entering when hasOldPicture:
      // Two drawings seen through each other are a blur: this one has an edge.
      // As fast as what is in front gets to its place.
      final shown = Curves.easeOut.transform((now / 150).clamp(0, 1));
      return (dx: 0, opacity: 1, reveal: shown);
    case TabRole.leaving when hasOldPicture:
      return switch (kind) {
        TabPartKind.picture => (dx: 0, opacity: now < 150 ? 1 : 0, reveal: 1),
        // Under the new page by then: not drawn at all, instead of faded.
        TabPartKind.rest => (
          dx: side * -24 * moved,
          opacity: now < 100 ? 1 : 0,
          reveal: 1,
        ),
        _ => (
          dx: side * -24 * moved,
          opacity:
              1 - Curves.easeInOut.transform(((now - 20) / 90).clamp(0, 1)),
          reveal: 1,
        ),
      };
    case TabRole.entering || TabRole.leaving:
      return _still;
  }
}
