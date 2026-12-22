import 'dart:async';
import 'dart:ui' as ui;

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/utils/share_card_view_model.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Picks the look of a shared picture (swipe the previews or tap a name) and
/// sends it.
class ShareCardSheet<S extends Enum> extends StatefulWidget {
  const ShareCardSheet({
    super.key,
    required this.viewModel,
    required this.size,
    required this.pictures,
    required this.labelOf,
    required this.cardBuilder,
    this.optionBuilder,
  });

  /// Owned by the route, not disposed here.
  final ShareCardViewModel<S> viewModel;

  /// The picture's, in pixels.
  final Size size;

  /// What the cards draw, loaded before one is turned into an image.
  final List<ImageProvider> pictures;
  final String Function(AppLocalizations l10n, S style) labelOf;

  /// One look, a `ShareCardFrame` with the boundary key it gets.
  final Widget Function(S style, GlobalKey boundaryKey) cardBuilder;

  /// A setting of the look on screen, under the names; it should keep its
  /// height from one look to the next.
  final Widget Function(S style)? optionBuilder;

  @override
  State<ShareCardSheet<S>> createState() => _ShareCardSheetState<S>();
}

class _ShareCardSheetState<S extends Enum> extends State<ShareCardSheet<S>> {
  static const Duration _picturesTimeout = Duration(seconds: 8);

  late final Map<S, GlobalKey> _boundaries = {
    for (final style in widget.viewModel.styles) style: GlobalKey(),
  };
  PageController? _pages;
  Future<void>? _pictures;

  /// The page a tapped name is sliding to; the ones it passes don't count.
  int? _slidingTo;
  Future<void>? _slide;

  @override
  void initState() {
    super.initState();
    unawaited(widget.viewModel.load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pictures ??= _loadPictures();
  }

  /// A picture that fails, or takes too long, keeps its placeholder.
  Future<void> _loadPictures() async {
    await Future.wait([
      for (final picture in widget.pictures)
        precacheImage(picture, context, onError: (_, _) {}),
    ]).timeout(_picturesTimeout, onTimeout: () => const []);
  }

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  Future<void> _selectTab(S style) async {
    if (style == widget.viewModel.style) return;
    unawaited(HapticFeedback.selectionClick());
    widget.viewModel.selectStyle(style);
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    final duration = AppMotion.of(context, AppMotion.pill);
    if (duration == Duration.zero) {
      pages.jumpToPage(style.index);
      return;
    }
    _slidingTo = style.index;
    await (_slide = pages.animateToPage(
      style.index,
      duration: duration,
      curve: Curves.easeOutCubic,
    ));
    if (_slidingTo != style.index) return;
    _slidingTo = null;
    // A finger may have stopped the slide on another page.
    if (mounted) _pageChanged(pages.page!.round());
  }

  void _pageChanged(int page) {
    if (_slidingTo != null) return;
    widget.viewModel.selectStyle(widget.viewModel.styles[page]);
  }

  /// The card on screen at its own size, whatever the preview's is.
  Future<Uint8List> _render() async {
    await _slide;
    await _pictures;
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _boundaries[widget.viewModel.style]?.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) throw StateError('The card is not on screen');
    final image = await boundary.toImage();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('The card could not be encoded');
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  Future<void> _share() async {
    final isShared = await widget.viewModel.share(_render);
    if (isShared || !mounted) return;
    showAppSnackBar(
      context,
      context.l10n.shareImageFailed,
      type: AppSnackBarType.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final l10n = context.l10n;
        final vm = widget.viewModel;
        final style = vm.style;
        final pages = style == null
            ? null
            : _pages ??= PageController(
                initialPage: style.index,
                viewportFraction: 0.86,
              );
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SheetDragHandle(),
                const SizedBox(height: 16),
                Flexible(
                  child: AspectRatio(
                    // Each page shows a card with room at its sides.
                    aspectRatio: widget.size.aspectRatio / 0.8,
                    child: pages == null
                        ? null
                        : PageView(
                            controller: pages,
                            onPageChanged: _pageChanged,
                            // Neighbours are drawn too, at its edges.
                            children: [
                              for (final look in widget.viewModel.styles)
                                Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: widget.cardBuilder(
                                        look,
                                        _boundaries[look]!,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        for (final look in widget.viewModel.styles) ...[
                          if (look.index > 0) const SizedBox(width: 6),
                          PillTab(
                            label: widget.labelOf(l10n, look),
                            active: look == style,
                            onTap: () => _selectTab(look),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (widget.optionBuilder case final option?
                    when style != null) ...[
                  const SizedBox(height: 8),
                  option(style),
                  const SizedBox(height: 8),
                ] else
                  const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: style == null || vm.isSharing ? null : _share,
                      icon: vm.isSharing
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(AppIcons.share, size: 20),
                      label: Text(l10n.shareImage),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
