import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/tabs/picture_blend.dart';
import 'package:anix/ui/core/tabs/tab_picture.dart';
import 'package:flutter/material.dart';

/// The [TabPicture] of a tab whose title changes: a new one fades in over the
/// old one once it is loaded, which stays when there is no other.
class TabPictureSwitch extends StatelessWidget {
  const TabPictureSwitch({
    super.key,
    required this.media,
    this.sharpCover = false,
  });

  final Media? media;
  final bool sharpCover;

  @override
  Widget build(BuildContext context) {
    final media = this.media;
    return PictureBlend(
      id: media?.id,
      image: media == null
          ? null
          : TabPicture.imageOf(media, sharpCover: sharpCover),
      child: media == null
          ? null
          : TabPicture(media: media, sharpCover: sharpCover),
    );
  }
}
