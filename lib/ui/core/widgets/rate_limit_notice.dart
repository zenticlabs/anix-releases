import 'dart:async';
import 'dart:math' as math;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Explains a long loader: a slim strip over [child] saying AniList limits
/// requests per minute, with the seconds left until [waitingUntil].
///
/// One for the whole app (`MaterialApp.builder`). It never takes touches, and
/// goes away by itself once nothing waits.
class RateLimitNotice extends StatefulWidget {
  const RateLimitNotice({
    super.key,
    required this.waitingUntil,
    required this.isOverNavigationBar,
    required this.child,
    this.now = DateTime.now,
  });

  /// When the requests waiting for quota go out; null when none waits.
  final ValueListenable<DateTime?> waitingUntil;

  /// Whether the main tabs are on screen, so the strip sits on top of their
  /// navigation bar instead of at the bottom edge. Read on every tick.
  final bool Function() isOverNavigationBar;

  final Widget child;
  final DateTime Function() now;

  /// Shorter waits pass for normal loading: no strip.
  static const Duration minWait = Duration(seconds: 3);

  @override
  State<RateLimitNotice> createState() => _RateLimitNoticeState();
}

class _RateLimitNoticeState extends State<RateLimitNotice> {
  Timer? _ticker;

  /// Seconds left; null while hidden.
  int? _seconds;

  /// Read out once: the first text, not every second of the countdown.
  int _announcedSeconds = 0;

  @override
  void initState() {
    super.initState();
    widget.waitingUntil.addListener(_onWaitChanged);
    _onWaitChanged();
  }

  @override
  void didUpdateWidget(RateLimitNotice oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waitingUntil == widget.waitingUntil) return;
    oldWidget.waitingUntil.removeListener(_onWaitChanged);
    widget.waitingUntil.addListener(_onWaitChanged);
    _onWaitChanged();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    widget.waitingUntil.removeListener(_onWaitChanged);
    super.dispose();
  }

  Duration? get _left => widget.waitingUntil.value?.difference(widget.now());

  void _onWaitChanged() {
    final left = _left;
    if (left == null) {
      _ticker?.cancel();
      _ticker = null;
      if (_seconds != null) setState(() => _seconds = null);
      return;
    }
    if (_ticker != null || left <= RateLimitNotice.minWait) return;
    _announcedSeconds = _secondsOf(left);
    setState(() => _seconds = _announcedSeconds);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final left = _left;
      if (left != null) setState(() => _seconds = _secondsOf(left));
    });
  }

  int _secondsOf(Duration left) =>
      math.max(1, (left.inMilliseconds / 1000).ceil());

  @override
  Widget build(BuildContext context) {
    final seconds = _seconds;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        widget.child,
        if (seconds != null) _buildStrip(context, seconds),
      ],
    );
  }

  Widget _buildStrip(BuildContext context, int seconds) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final systemBar = MediaQuery.paddingOf(context).bottom;
    // The bar's height plus the shell's 1 px top border.
    final barHeight = (NavigationBarTheme.of(context).height ?? 80) + 1;
    final overBar = keyboard == 0 && widget.isOverNavigationBar();
    return Positioned(
      left: 0,
      right: 0,
      bottom: overBar ? barHeight + systemBar : keyboard,
      child: IgnorePointer(
        child: Semantics(
          liveRegion: true,
          label: context.l10n.rateLimitWaiting(_announcedSeconds),
          excludeSemantics: true,
          child: Material(
            color: AppTheme.surfaceElevated,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                8 + (overBar ? 0 : systemBar),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    AppIcons.clock,
                    size: 16,
                    color: AppTheme.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      context.l10n.rateLimitWaiting(seconds),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
