import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:flutter/material.dart';

/// A notification as Android shows it: it comes from over the screen, stays a
/// moment and leaves by itself.
class WelcomeAlertExample extends StatefulWidget {
  const WelcomeAlertExample({
    super.key,
    required this.alert,
    required this.episode,
  });

  final WelcomeAlert alert;

  /// Of an anime in the list, which is what one of these would be about.
  final ({String title, int episode})? episode;

  @override
  State<WelcomeAlertExample> createState() => _WelcomeAlertExampleState();
}

class _WelcomeAlertExampleState extends State<WelcomeAlertExample>
    with SingleTickerProviderStateMixin {
  static const _stay = 4200.0;
  static const _whole = 5000.0;

  late final _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _whole.toInt()),
  );

  /// 1 over the screen, 0 at its place.
  late final _away = TweenSequence<double>([
    TweenSequenceItem(tween: ConstantTween(1), weight: 200),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1,
        end: 0,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 450,
    ),
    TweenSequenceItem(tween: ConstantTween(0), weight: _stay - 650),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0,
        end: 1,
      ).chain(CurveTween(curve: Curves.easeInCubic)),
      weight: 300,
    ),
    TweenSequenceItem(tween: ConstantTween(1), weight: _whole - _stay - 300),
  ]).animate(_controller);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.value > 0 || _controller.isAnimating) return;
    // Still, it stays: it is the picture of what is offered.
    MediaQuery.disableAnimationsOf(context)
        ? _controller.value = _stay / 2 / _whole
        : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final episode = widget.episode ?? (title: 'ONE PIECE', episode: 1185);
    final (title, body) = switch (widget.alert) {
      WelcomeAlert.episodes => (
        episode.title,
        l10n.episodeAlertBody(episode.episode),
      ),
      WelcomeAlert.seasons => (episode.title, l10n.notifRelatedAdded.trim()),
      WelcomeAlert.social => ('mika', l10n.notifActivityReply.trim()),
    };
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _away,
        builder: (context, child) => FractionalTranslation(
          translation: Offset(0, -2 * _away.value),
          child: child,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: HorizonColors.controlOn,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              ClipOval(
                child: Image.asset(
                  'assets/images/share_card/icon_ink.webp',
                  width: 28,
                  height: 28,
                  cacheWidth: 96,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _line.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          '  •  ${l10n.timeAgoNow}',
                          style: _line.copyWith(
                            fontSize: 12.5,
                            color: HorizonColors.textSoft,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _line,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// In Android's own font, as the real ones.
  static const _line = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 14,
    height: 1.45,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    color: HorizonColors.text,
  );
}
