import 'dart:async';
import 'dart:math' as math;

import 'package:anix/core/theme/app_nav_style.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/delayed_entrance.dart';
import 'package:anix/ui/features/welcome/view_models/welcome_view_model.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_alert_example.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_card.dart';
import 'package:anix/ui/features/welcome/views/widgets/welcome_suri.dart';
import 'package:flutter/material.dart';

/// Suri's card over the main tabs, right above the bar, the first time of an
/// account. The page behind it is the real one: it melts into its own ground
/// behind her and the card, and can be scrolled, but not tapped. Nothing once
/// the card is gone.
class WelcomeLayer extends StatefulWidget {
  const WelcomeLayer({
    super.key,
    required this.viewModel,
    required this.navStyle,
    required this.onImport,
  });

  final WelcomeViewModel viewModel;
  final AppNavStyle navStyle;
  final VoidCallback onImport;

  @override
  State<WelcomeLayer> createState() => _WelcomeLayerState();
}

class _WelcomeLayerState extends State<WelcomeLayer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    reverseDuration: const Duration(milliseconds: 260),
  );

  /// The step on the card, still there while it leaves.
  WelcomeStep? _step;
  bool _isNew = false;

  WelcomeViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status.isDismissed && _vm.step == null) setState(() => _step = null);
    });
    _vm.addListener(_onChanged);
    _step = _vm.step;
    _isNew = _vm.isNewAccount;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_step != null && _controller.isDismissed) _enter();
  }

  /// After the covers of a list, which come first.
  Duration get _delay => Duration(milliseconds: _isNew ? 150 : 450);
  static const _rise = Duration(milliseconds: 450);

  void _enter() {
    _controller.duration = _delay + _rise;
    MediaQuery.disableAnimationsOf(context)
        ? _controller.value = 1
        : _controller.forward();
  }

  void _onChanged() {
    final step = _vm.step;
    final wasGone = _step == null;
    setState(() {
      if (step == null) return;
      _step = step;
      _isNew = _vm.isNewAccount;
    });
    if (step != null && wasGone) return _enter();
    if (step == null && !wasGone) {
      MediaQuery.disableAnimationsOf(context)
          ? _controller.value = 0
          : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _vm.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  Future<void> _acceptAlerts() async {
    final l10n = context.l10n;
    try {
      await _vm.acceptAlerts();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.errorText(e), type: AppSnackBarType.error);
    }
  }

  /// 0 to 1 as the card comes, a hair over it; straight on the way out.
  double get _shown {
    if (_controller.status == AnimationStatus.reverse) {
      return 1 - Curves.easeInCubic.transform(1 - _controller.value);
    }
    final start =
        _delay.inMicroseconds / (_delay + _rise).inMicroseconds.toDouble();
    return Interval(
      start,
      1,
      curve: DelayedEntrance.bounce,
    ).transform(_controller.value);
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    if (step == null) return const SizedBox.shrink();
    final ground = _isNew ? AppTheme.amoledBlack : HorizonColors.page;
    final example = _vm.example;
    return Stack(
      fit: StackFit.expand,
      children: [
        // A tap on the page would open something under the card.
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: () {},
          onLongPress: () {},
        ),
        // Explore is all colors, which would draw more attention than the card.
        if (_isNew)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => ColoredBox(
                color: ground.withValues(alpha: 0.6 * _shown.clamp(0, 1)),
              ),
            ),
          ),
        LayoutBuilder(
          builder: (context, box) => Align(
            alignment: Alignment.bottomCenter,
            child: _card(context, step, ground, box.maxHeight),
          ),
        ),
        if (example != null)
          Positioned(
            left: 12,
            right: 12,
            top: MediaQuery.viewPaddingOf(context).top + 6,
            child: WelcomeAlertExample(
              key: ValueKey(example.times),
              alert: example.alert,
              episode: _vm.exampleEpisode,
            ),
          ),
      ],
    );
  }

  /// How far over the card the page melts: more where Suri stands on it, less
  /// where the titles are what one is choosing about.
  static double _fadeOf(WelcomeStep step) => switch (step) {
    WelcomeStep.list => 88,
    WelcomeStep.greeting => 110,
    WelcomeStep.navBar => 150,
    WelcomeStep.alerts => 176,
  };

  Widget _card(
    BuildContext context,
    WelcomeStep step,
    Color ground,
    double height,
  ) {
    // The same place over both bars.
    final foot = widget.navStyle == AppNavStyle.floating
        ? MediaQuery.paddingOf(context).bottom + 8
        : 10.0;
    final suri = WelcomeSuri.sizeOf(step);
    final overlap = WelcomeSuri.overlapOf(step);
    final top = MediaQuery.viewPaddingOf(context).top;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: math.max(_fadeOf(step), suri)),
      duration: AppMotion.of(context, const Duration(milliseconds: 260)),
      curve: Curves.easeOutCubic,
      builder: (context, room, card) => AnimatedBuilder(
        animation: _controller,
        child: card,
        builder: (context, card) {
          final shown = _shown;
          final fade = math.min(_fadeOf(step), room);
          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: shown.clamp(0, 1),
                    child: Column(
                      children: [
                        SizedBox(height: room - fade),
                        _melt(ground, fade),
                        Expanded(
                          child: ColoredBox(
                            color: ground,
                            child: const SizedBox.expand(),
                          ),
                        ),
                        _foot(ground, foot),
                      ],
                    ),
                  ),
                ),
              ),
              FractionalTranslation(
                translation: Offset(0, 1 - shown),
                child: Stack(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(10, room, 10, foot),
                      child: card,
                    ),
                    Positioned(
                      right: 28,
                      top: room - suri + overlap,
                      child: WelcomeSuri(
                        key: ValueKey(step),
                        step: step,
                        delay: _vm.isFirst && _controller.isAnimating
                            ? _delay + const Duration(milliseconds: 250)
                            : const Duration(milliseconds: 80),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: math.max(200, height - foot - top - suri),
        ),
        child: WelcomeCard(
          step: step,
          viewModel: _vm,
          onImport: widget.onImport,
          onAlerts: _acceptAlerts,
        ),
      ),
    );
  }

  Widget _melt(Color ground, double height) => Container(
    height: height,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.55, 0.96],
        colors: [
          ground.withValues(alpha: 0),
          ground.withValues(alpha: 0.82),
          ground,
        ],
      ),
    ),
  );

  /// Under the card the page almost goes out too, down to the edge; whole over
  /// the fixed bar, where the little left would only be cut lines of text.
  Widget _foot(Color ground, double height) => Container(
    height: height,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, 0.3],
        colors: [
          ground,
          ground.withValues(
            alpha: switch (widget.navStyle) {
              AppNavStyle.fixed => 1,
              AppNavStyle.floating => _isNew ? 0.86 : 0.69,
            },
          ),
        ],
      ),
    ),
  );
}
