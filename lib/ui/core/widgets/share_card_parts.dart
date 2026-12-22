/// What the pictures people share out of the app (Compare, the year) are
/// built from. Sizes are in the picture's own pixels, and colors are the
/// brand's, not the accent.
library;

import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/score_scale.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

const String _assets = 'assets/images/share_card';

/// A picture of the app's own, such as one of Suri.
AssetImage shareCardAsset(String name) => AssetImage('$_assets/$name.webp');

/// The pictures at [urls], to load before a card is turned into an image.
List<ImageProvider> shareCardPictures(Iterable<String?> urls) => [
  for (final url in urls.toSet())
    if (url != null && url.isNotEmpty) CachedNetworkImageProvider(url),
];

/// A 0–10 score in the account's system, without a useless ".0".
String shareCardScore(double score10) => score10 <= 0
    ? '–'
    : ScoreScale.text(score10 * 10).replaceFirst(RegExp(r'\.0$'), '');

/// The heavy, tight lettering of names, labels and headlines.
TextStyle shareCardTitle(double size, {Color color = AppTheme.brandInk}) =>
    TextStyle(
      fontSize: size,
      height: 1.08,
      fontWeight: FontWeight.w800,
      letterSpacing: size * -0.04,
      color: color,
    );

TextStyle shareCardText(double size, {Color color = AppTheme.brandInk}) =>
    TextStyle(
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: color,
    );

/// Big figures: the affinity and the scores.
TextStyle shareCardFigure(double size, {Color color = AppTheme.brandInk}) =>
    TextStyle(
      fontSize: size,
      height: 0.8,
      leadingDistribution: TextLeadingDistribution.even,
      fontWeight: FontWeight.w800,
      letterSpacing: size * -0.06,
      fontFeatures: AppTheme.tabularFigures,
      color: color,
    );

/// One line that shrinks when it is longer than its place.
class ShareCardLine extends StatelessWidget {
  const ShareCardLine(
    this.text, {
    super.key,
    required this.style,
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, maxLines: 1, softWrap: false, style: style),
  );
}

/// A person's picture in an ink ring drawn outside its [size].
class ShareCardAvatar extends StatelessWidget {
  const ShareCardAvatar({
    super.key,
    required this.url,
    required this.size,
    this.ring = 8,
  });

  final String? url;
  final double size;
  final double ring;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      color: AppTheme.brandCream,
      shape: CircleBorder(
        side: BorderSide(
          color: AppTheme.brandInk,
          width: ring,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
    ),
    child: ClipOval(
      child: SizedBox.square(
        dimension: size,
        child: ShareCardPicture(
          url: url,
          fallback: AppIcons.personFilled,
          iconSize: size * 0.5,
        ),
      ),
    ),
  );
}

/// A title's cover, [width] wide in the covers' own shape.
class ShareCardCover extends StatelessWidget {
  const ShareCardCover({
    super.key,
    required this.media,
    required this.width,
    this.edge = 0,
  });

  final Media media;
  final double width;

  /// The ink frame, drawn inside [width].
  final double edge;

  static const double heightRatio = 1.43;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: width * heightRatio,
    padding: EdgeInsets.all(edge),
    decoration: BoxDecoration(
      color: AppTheme.brandInk,
      borderRadius: BorderRadius.circular(width * 0.1),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(width * 0.1 - edge * 0.7),
      child: ShareCardPicture(
        url: media.bestCover,
        fallback: AppIcons.movie,
        iconSize: width * 0.3,
      ),
    ),
  );
}

/// A network picture that fills its place, [fallback] until it is there.
class ShareCardPicture extends StatelessWidget {
  const ShareCardPicture({
    super.key,
    required this.url,
    required this.fallback,
    required this.iconSize,
  });

  final String? url;
  final IconData fallback;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: AppTheme.brandMist,
      child: Center(
        child: Icon(fallback, size: iconSize, color: AppTheme.brandInk),
      ),
    );
    final address = url;
    if (address == null || address.isEmpty) return placeholder;
    // Not `MediaCover`: the image waits for these very providers, and it is
    // drawn at its own size, not at the preview's.
    return Image(
      image: CachedNetworkImageProvider(address),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// The app's icon and name.
class ShareCardLogo extends StatelessWidget {
  const ShareCardLogo({
    super.key,
    required this.icon,
    required this.size,
    required this.color,
  });

  /// `icon_sun` over ink, `icon_ink` over light colors.
  final String icon;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image(image: shareCardAsset(icon), width: size, height: size),
      ),
      SizedBox(width: size * 0.2),
      Text('AniX', style: shareCardTitle(size * 0.7, color: color)),
    ],
  );
}
