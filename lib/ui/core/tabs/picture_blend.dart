import 'dart:async';

import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

/// Shows [child], the picture [id]; another one waits until [image] is loaded
/// and then fades in over the old one, which stays whole under it. Without a
/// new picture the old one stays.
class PictureBlend extends StatefulWidget {
  const PictureBlend({
    super.key,
    required this.id,
    required this.image,
    required this.child,
  });

  final Object? id;
  final ImageProvider? image;
  final Widget? child;

  @override
  State<PictureBlend> createState() => _PictureBlendState();
}

class _Layer {
  _Layer(this.id, this.child, this.opacity);

  final Object? id;
  Widget child;
  final AnimationController opacity;
}

class _PictureBlendState extends State<PictureBlend>
    with TickerProviderStateMixin {
  /// From the bottom up; the ones below the last leave once it is whole.
  final _layers = <_Layer>[];
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    final child = widget.child;
    if (child != null) _add(child, isWhole: true);
  }

  void _add(Widget child, {required bool isWhole}) {
    final opacity = AnimationController(
      vsync: this,
      value: isWhole ? 1 : 0,
      duration: AppMotion.picture,
    );
    final layer = _Layer(widget.id, child, opacity);
    _layers.add(layer);
    if (isWhole) return;
    opacity
      ..addStatusListener((status) {
        if (status.isCompleted && mounted) {
          setState(() => _dropBelow(layer));
        }
      })
      ..forward();
  }

  void _dropBelow(_Layer layer) {
    while (_layers.isNotEmpty && _layers.first != layer) {
      _layers.removeAt(0).opacity.dispose();
    }
  }

  @override
  void didUpdateWidget(PictureBlend oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child == null) {
      _requestId++;
      return;
    }
    if (_layers.isEmpty) {
      _add(child, isWhole: true);
    } else if (_layers.last.id == widget.id) {
      _requestId++;
      _layers.last.child = child;
    } else if (oldWidget.id != widget.id || oldWidget.child == null) {
      unawaited(_bring());
    }
  }

  Future<void> _bring() async {
    final id = ++_requestId;
    final image = widget.image;
    if (image != null) {
      await precacheImage(image, context, onError: (_, _) {});
    }
    final child = widget.child;
    if (!mounted || id != _requestId || child == null) return;
    setState(() {
      if (MediaQuery.disableAnimationsOf(context)) {
        _add(child, isWhole: true);
        _dropBelow(_layers.last);
      } else {
        _add(child, isWhole: false);
      }
    });
  }

  @override
  void dispose() {
    for (final layer in _layers) {
      layer.opacity.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      for (final layer in _layers)
        FadeTransition(
          key: ObjectKey(layer),
          opacity: layer.opacity,
          child: layer.child,
        ),
    ],
  );
}
