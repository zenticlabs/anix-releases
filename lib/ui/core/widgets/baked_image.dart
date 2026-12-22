import 'dart:async';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// The network picture at [url] redrawn once by [bake] (blurred, toned) and
/// then only stretched over its parent, so the effect costs nothing per frame:
/// a live `ImageFiltered` or `ColorFiltered` fills a layer of its own on every
/// frame of a scroll. Empty until it is ready and when it can't be loaded.
class BakedImage extends StatefulWidget {
  const BakedImage({
    super.key,
    required this.url,
    required this.decodeWidth,
    required this.bake,
    required this.fadeIn,
    this.alignment = Alignment.center,
  });

  final String url;

  /// Width [bake] gets the picture at; smaller ones are not scaled up.
  final int decodeWidth;

  /// Draws the effect into a new image; the source is disposed afterwards.
  final Future<ui.Image> Function(ui.Image source) bake;

  /// How long a picture that had to be loaded takes to appear.
  final Duration fadeIn;
  final Alignment alignment;

  /// Runs [paint] on a canvas of [width] × [height] and keeps the result.
  static Future<ui.Image> draw(
    int width,
    int height,
    void Function(Canvas canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }

  @override
  State<BakedImage> createState() => _BakedImageState();
}

class _BakedImageState extends State<BakedImage> {
  ImageStream? _stream;
  late final _listener = ImageStreamListener(
    (info, wasCached) => unawaited(_bake(info, wasCached)),
    onError: (_, _) {},
  );
  ui.Image? _baked;
  bool _wasCached = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(BakedImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) _load();
  }

  void _load() {
    _stream?.removeListener(_listener);
    _stream = ResizeImage(
      CachedNetworkImageProvider(widget.url),
      width: widget.decodeWidth,
    ).resolve(ImageConfiguration.empty)..addListener(_listener);
  }

  Future<void> _bake(ImageInfo info, bool wasCached) async {
    final url = widget.url;
    final ui.Image baked;
    try {
      baked = await widget.bake(info.image);
    } finally {
      info.dispose();
    }
    if (!mounted || url != widget.url) return baked.dispose();
    setState(() {
      _wasCached = wasCached;
      _baked?.dispose();
      _baked = baked;
    });
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    _baked?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _baked;
    return AnimatedOpacity(
      opacity: image == null ? 0 : 1,
      duration: _wasCached ? Duration.zero : widget.fadeIn,
      child: RawImage(
        image: image,
        fit: BoxFit.cover,
        alignment: widget.alignment,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.low,
      ),
    );
  }
}
