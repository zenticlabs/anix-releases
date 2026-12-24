import 'dart:async';
import 'dart:ui' as ui;

import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Dissolves what was on screen into the new [child] when [section] changes.
/// The old one lies whole over the new one, already whole too, so nothing gets
/// darker on the way; it waits a moment for the new pictures. Just switches with reduced motion.
class SectionBlend extends StatefulWidget {
  const SectionBlend({super.key, required this.section, required this.child});

  final Object? section;
  final Widget child;

  /// Whether [context] is under one that is changing: what appears there has
  /// no entrance of its own.
  static bool isBlending(BuildContext context) =>
      context.findAncestorStateOfType<_SectionBlendState>()?._isBlending ??
      false;

  @override
  State<SectionBlend> createState() => _SectionBlendState();
}

class _SectionBlendState extends State<SectionBlend>
    with TickerProviderStateMixin {
  /// How long the old section waits for the pictures of the new one: from the
  /// disk they take less, from the network it goes without them.
  static const _longestWait = Duration(milliseconds: 200);

  final _boundary = GlobalKey();
  late final AnimationController _progress;
  late final Ticker _wait;
  late final _oldOpacity = _progress.drive(
    Tween<double>(begin: 1, end: 0).chain(CurveTween(curve: Curves.easeInOut)),
  );
  ui.Image? _old;

  bool get _isBlending => _wait.isActive || _progress.isAnimating;

  @override
  void initState() {
    super.initState();
    _wait = createTicker((elapsed) {
      final isLoading =
          PaintingBinding.instance.imageCache.pendingImageCount > 0;
      if (isLoading && elapsed < _longestWait) return;
      _wait.stop();
      unawaited(_progress.forward(from: 0));
    });
    _progress = AnimationController(vsync: this, value: 1)
      ..addStatusListener((status) {
        if (status.isCompleted) setState(_drop);
      });
  }

  @override
  void didUpdateWidget(SectionBlend oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.section == widget.section) return;
    final duration = AppMotion.of(context, AppMotion.section);
    // A tab out of sight changes unseen.
    if (duration == Duration.zero || !TickerMode.valuesOf(context).enabled) {
      return;
    }
    final now = _capture();
    if (now == null) return;
    _drop();
    _old = now;
    _progress
      ..duration = duration
      ..value = 0;
    _wait.stop();
    unawaited(_wait.start());
  }

  /// What was last painted, over the page's color; null when there is nothing.
  ui.Image? _capture() {
    final page = _boundary.currentContext?.findRenderObject();
    if (page is! RenderRepaintBoundary || !page.hasSize || page.size.isEmpty) {
      return null;
    }
    final ui.Image picture;
    try {
      picture = page.toImageSync(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
      // Not painted yet, or (in debug builds) about to be: a plain switch.
      // ignore: avoid_catching_errors
    } on Error {
      return null;
    }
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(AppTheme.amoledBlack, BlendMode.src)
      ..drawImage(picture, Offset.zero, Paint());
    final drawing = recorder.endRecording();
    final whole = drawing.toImageSync(picture.width, picture.height);
    drawing.dispose();
    picture.dispose();
    return whole;
  }

  void _drop() {
    _old?.dispose();
    _old = null;
  }

  @override
  void dispose() {
    _wait.dispose();
    _progress.dispose();
    _drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    key: _boundary,
    child: Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_old case final old?)
          IgnorePointer(
            child: RawImage(
              image: old,
              fit: BoxFit.fill,
              opacity: _oldOpacity,
              filterQuality: FilterQuality.low,
            ),
          ),
      ],
    ),
  );
}
