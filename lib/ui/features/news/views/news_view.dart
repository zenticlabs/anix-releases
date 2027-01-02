import 'dart:async';

import 'package:anix/core/config/app_config.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/delayed_entrance.dart';
import 'package:anix/ui/features/news/views/widgets/news_scene.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// What is new after an update (`AppConfig.news`), told as stories: one thing
/// at a time, which passes by itself, with a tap or a swipe, and waits while a
/// finger holds it. The button leaves at any moment.
class NewsView extends StatefulWidget {
  const NewsView({super.key, this.hasAniXForum = AppConfig.aniXForumUrl != ''});

  /// Whether this build has the forum its last page is about.
  final bool hasAniXForum;

  @override
  State<NewsView> createState() => _NewsViewState();
}

class _NewsViewState extends State<NewsView>
    with SingleTickerProviderStateMixin {
  late final _pages = [
    for (final page in NewsPage.values)
      if (page != NewsPage.aniXForum || widget.hasAniXForum) page,
  ];

  /// The bar of the page on screen, which opens the next one when full.
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4600),
  );
  int _index = 0;
  bool get _isStill => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _time.addStatusListener((status) {
      if (status.isCompleted && !_isStill) _show(_index + 1);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  /// With reduced motion nothing passes by itself.
  void _run() => _isStill ? _time.value = 1 : unawaited(_time.forward());

  /// The last one stays.
  void _show(int index) {
    if (index < 0 || index >= _pages.length) return _run();
    setState(() => _index = index);
    _time.value = 0;
    _run();
  }

  void _onTapUp(TapUpDetails details) {
    final isBack =
        details.localPosition.dx < MediaQuery.sizeOf(context).width * 0.3;
    _show(_index + (isBack ? -1 : 1));
  }

  void _onSwipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    speed == 0 ? _run() : _show(_index + (speed < 0 ? 1 : -1));
  }

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_index];
    final insets = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.amoledBlack,
        body: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (_) => _time.stop(),
              onTapUp: _onTapUp,
              // Held, it waits; let go, it goes on.
              onTapCancel: _run,
              onLongPressStart: (_) => _time.stop(),
              onLongPressEnd: (_) => _run(),
              onHorizontalDragStart: (_) => _time.stop(),
              onHorizontalDragEnd: _onSwipe,
              onHorizontalDragCancel: _run,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: insets.top + 12),
                  _bars(),
                  _tag(context),
                  _words(context, page),
                  Expanded(child: NewsScene(page, key: ValueKey(page))),
                  // Behind the button.
                  SizedBox(height: 102 + insets.bottom),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: _button(context, insets.bottom),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bars() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    child: AnimatedBuilder(
      animation: _time,
      builder: (context, _) => Row(
        spacing: 6,
        children: [
          for (var i = 0; i < _pages.length; i++)
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  minHeight: 4,
                  value: i == _index ? _time.value : (i < _index ? 1 : 0),
                  color: HorizonColors.text,
                  backgroundColor: HorizonColors.controlSelected,
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _tag(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      padding: const EdgeInsets.fromLTRB(13, 9, 17, 9),
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        color: HorizonColors.text,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Icon(AppIcons.check, size: 19, color: AppTheme.amoledBlack),
          Flexible(
            child: Text(
              context.l10n.newsTag,
              style: const TextStyle(
                fontSize: 15,
                letterSpacing: 0,
                fontWeight: FontWeight.w800,
                color: AppTheme.amoledBlack,
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _words(BuildContext context, NewsPage page) {
    final l10n = context.l10n;
    final (title, message) = switch (page) {
      NewsPage.rework => (l10n.newsRework, l10n.newsReworkMessage),
      NewsPage.list => (l10n.newsList, l10n.newsListMessage),
      NewsPage.duel => (l10n.newsDuel, l10n.newsDuelMessage),
      NewsPage.aniXForum => (l10n.newsAniXForum, l10n.newsAniXForumMessage),
    };
    final isOpening = page == NewsPage.rework;
    Widget line(int delay, String text, TextStyle style) => DelayedEntrance(
      key: ValueKey((page, delay)),
      delay: Duration(milliseconds: delay),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      builder: (_, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - t)),
          child: child,
        ),
      ),
      // One line each, whatever the size of the letters.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, style: style),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: isOpening ? 10 : 6,
        children: [
          line(
            150,
            title,
            TextStyle(
              fontSize: isOpening ? 54 : 29,
              height: isOpening ? 1.04 : 1.15,
              letterSpacing: isOpening ? -2.4 : -1,
              fontWeight: FontWeight.w800,
              color: HorizonColors.text,
            ),
          ),
          line(
            250,
            message,
            const TextStyle(
              fontSize: 16,
              height: 1.35,
              letterSpacing: 0,
              fontWeight: FontWeight.w500,
              color: HorizonColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, double inset) => Container(
    width: double.infinity,
    color: AppTheme.amoledBlack,
    padding: EdgeInsets.fromLTRB(24, 22, 24, inset + 24),
    child: FilledButton(
      onPressed: () {
        unawaited(HapticFeedback.lightImpact());
        unawaited(Navigator.of(context).maybePop());
      },
      style: FilledButton.styleFrom(
        backgroundColor: HorizonColors.accent,
        foregroundColor: HorizonColors.page,
        minimumSize: const Size.fromHeight(56),
        shape: const StadiumBorder(),
      ),
      child: Text(
        context.l10n.newsStart,
        style: const TextStyle(
          fontSize: 17,
          letterSpacing: 0,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}
