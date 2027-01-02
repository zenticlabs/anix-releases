import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/auth/view_models/onboarding_view_model.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_avatar.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_linking_overlay.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_login_panel.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_picture.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_slide_card.dart';
import 'package:anix/ui/features/auth/views/widgets/onboarding_slide_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The first screen: three slides about what the app does, each over the cover
/// of a trending title that changes every time around, and the sign-in below.
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
  });

  /// Owned by `AppRoutes.onboarding`, not disposed here.
  final OnboardingViewModel viewModel;
  final AuthViewModel authViewModel;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const _slideTime = Duration(milliseconds: 4500);

  /// Slides shown so far: every three, each topic takes its next title.
  int _step = 0;
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;

  static final int _count = OnboardingTopic.values.length;

  OnboardingTopic get _topic => OnboardingTopic.values[_step % _count];

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: _restartTimer,
      onShow: _restartTimer,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restartTimer();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) return;
    // Out of sight the slides would go on fetching pictures.
    if (!WidgetsBinding.instance.framesEnabled) return;
    _timer = Timer(_slideTime, () => unawaited(_advance()));
  }

  /// The next slide, once its pictures are there.
  Future<void> _advance() async {
    final step = _step;
    final next = step + 1;
    final topic = OnboardingTopic.values[next % _count];
    final media = widget.viewModel.titleFor(topic, next ~/ _count);
    await Future.wait([
      for (final image in [
        ?OnboardingPicture.imageOf(context, media),
        if (media != null && topic == OnboardingTopic.compare)
          for (final url in widget.viewModel.facesOf(media).take(2))
            OnboardingAvatar.imageOf(context, url),
      ])
        precacheImage(image, context, onError: (_, _) {}),
    ]);
    // Someone may have changed the slide meanwhile.
    if (mounted && step == _step) _show(next);
  }

  void _show(int step) {
    setState(() => _step = step);
    _restartTimer();
  }

  /// Tapping the current topic brings its next title.
  void _select(OnboardingTopic topic) {
    HapticFeedback.selectionClick();
    _show(
      topic == _topic ? _step + _count : _step - _step % _count + topic.index,
    );
  }

  void _swipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed < 0) _show(_step + 1);
    if (speed > 0 && _step > 0) _show(_step - 1);
  }

  @override
  Widget build(BuildContext context) {
    final authViewModel = widget.authViewModel;
    return ListenableBuilder(
      listenable: Listenable.merge([authViewModel, widget.viewModel]),
      builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: Stack(
            children: [
              // Scrolls only when large text doesn't fit.
              GestureDetector(
                onHorizontalDragEnd: _swipe,
                child: CustomScrollView(
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: _slide(context)),
                          _foot(context),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (authViewModel.isSigningIn)
                const Positioned.fill(child: OnboardingLinkingOverlay()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slide(BuildContext context) {
    final media = widget.viewModel.titleFor(_topic, _step ~/ _count);
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Positioned.fill(
          child: OnboardingPicture(
            media: media,
            shade: widget.viewModel.shadeFor(media),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            MediaQuery.paddingOf(context).top +
                OnboardingPicture.nameHeight +
                24,
            24,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.picture),
                switchInCurve: Curves.easeOutCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: media == null
                    ? const SizedBox(height: 80)
                    : OnboardingSlideCard(
                        key: ValueKey(_step),
                        topic: _topic,
                        media: media,
                        faces: widget.viewModel.facesOf(media),
                      ),
              ),
              _pills(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pills(BuildContext context) {
    final l10n = context.l10n;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final topic in OnboardingTopic.values)
            PillTab(
              label: switch (topic) {
                OnboardingTopic.track => l10n.onboardingTrack,
                OnboardingTopic.newEpisodes => l10n.onboardingEpisodes,
                OnboardingTopic.compare => l10n.onboardingCompare,
              },
              active: topic == _topic,
              onTap: () => _select(topic),
            ),
        ],
      ),
    );
  }

  Widget _foot(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      24,
      28,
      24,
      12 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingSlideText(topic: _topic),
        const SizedBox(height: 26),
        OnboardingLoginPanel(vm: widget.authViewModel),
      ],
    ),
  );
}
