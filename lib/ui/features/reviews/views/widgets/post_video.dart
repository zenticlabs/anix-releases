import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// A video in someone's post. Files play here once tapped, and nothing is
/// downloaded before; YouTube's show their cover and open there.
class PostVideo extends StatefulWidget {
  const PostVideo({super.key, required this.url, required this.onOpenUrl});

  final String url;
  final ValueChanged<String> onOpenUrl;

  @override
  State<PostVideo> createState() => _PostVideoState();
}

class _PostVideoState extends State<PostVideo> {
  VideoPlayerController? _controller;
  bool _isLoading = false;

  late final String? _youtubeId = youtubeId(widget.url);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Another screen on top: its sound would go on.
    if (!TickerMode.valuesOf(context).enabled) unawaited(_controller?.pause());
  }

  @override
  void dispose() {
    unawaited(_controller?.dispose());
    super.dispose();
  }

  Future<void> _onTap() async {
    if (_youtubeId != null) {
      widget.onOpenUrl(widget.url);
      return;
    }
    if (_isLoading) return;
    final current = _controller;
    if (current != null) {
      await (current.value.isPlaying ? current.pause() : current.play());
      return;
    }
    setState(() => _isLoading = true);
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    try {
      await controller.initialize();
      await controller.setLooping(true);
    } catch (_) {
      unawaited(controller.dispose());
      if (!mounted) return;
      setState(() => _isLoading = false);
      // A format the phone can't play: the browser may.
      widget.onOpenUrl(widget.url);
      return;
    }
    if (!mounted) {
      unawaited(controller.dispose());
      return;
    }
    setState(() {
      _isLoading = false;
      _controller = controller;
    });
    if (TickerMode.valuesOf(context).enabled) await controller.play();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return Semantics(
      button: true,
      label: context.l10n.reviewVideo,
      child: GestureDetector(
        onTap: _onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: AppTheme.surfaceBase,
            child: controller == null
                ? AspectRatio(aspectRatio: 16 / 9, child: _cover(context))
                : ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 440),
                    child: AspectRatio(
                      aspectRatio: controller.value.aspectRatio,
                      child: _player(context, controller),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _cover(BuildContext context) {
    final id = _youtubeId;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (id != null)
          CachedNetworkImage(
            imageUrl: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
            fit: BoxFit.cover,
            memCacheWidth: 480,
            errorWidget: (_, _, _) => const SizedBox.shrink(),
          ),
        Center(
          child: _isLoading
              ? const CircularProgressIndicator()
              : const _PlayButton(),
        ),
        if (id != null)
          const Positioned(
            left: 10,
            bottom: 8,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.amoledBlack,
                borderRadius: BorderRadius.all(Radius.circular(6)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  'YouTube',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _player(BuildContext context, VideoPlayerController controller) =>
      Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(controller),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) => value.isPlaying
                ? const SizedBox.shrink()
                : const Center(child: _PlayButton()),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: VideoProgressIndicator(
              controller,
              allowScrubbing: true,
              padding: const EdgeInsets.only(top: 14),
              colors: VideoProgressColors(
                playedColor: Theme.of(context).colorScheme.primary,
                bufferedColor: AppTheme.textMuted,
                backgroundColor: AppTheme.borderSubtle,
              ),
            ),
          ),
        ],
      );
}

class _PlayButton extends StatelessWidget {
  const _PlayButton();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppTheme.amoledBlack,
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: EdgeInsets.all(14),
      child: Icon(AppIcons.play, size: 22, color: AppTheme.textPrimary),
    ),
  );
}

/// The video's id in a YouTube address; null for any other.
String? youtubeId(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  final host = uri.host.replaceFirst(RegExp(r'^(www|m|music)\.'), '');
  final parts = uri.pathSegments;
  final id = switch (host) {
    'youtu.be' => parts.firstOrNull,
    'youtube.com' || 'youtube-nocookie.com' =>
      uri.queryParameters['v'] ??
          (parts.length > 1 &&
                  const {'embed', 'shorts', 'live', 'v'}.contains(parts.first)
              ? parts[1]
              : null),
    _ => null,
  };
  return id != null && RegExp(r'^[\w-]{6,20}$').hasMatch(id) ? id : null;
}
