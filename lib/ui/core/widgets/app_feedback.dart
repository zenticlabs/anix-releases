import 'dart:async';

import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

enum AppSnackBarType { info, success, error }

OverlayEntry? _activeToastEntry;

/// Shows a notice at the top, over every route. [context] must be below the
/// Navigator and still mounted; the route it belongs to may be closing. The
/// overlay's own context does too, for a notice that outlives its screen.
void showAppSnackBar(
  BuildContext context,
  String message, {
  AppSnackBarType type = AppSnackBarType.info,
  String? actionLabel,
  VoidCallback? onAction,
  SuriPose? pose,
}) {
  final overlay = switch (context) {
    StatefulElement(:final OverlayState state) => state,
    _ => Overlay.maybeOf(context, rootOverlay: true),
  };
  if (overlay == null) return;

  final previous = _activeToastEntry;
  _activeToastEntry = null;
  if (previous != null && previous.mounted) {
    previous.remove();
  }

  final duration = switch (type) {
    AppSnackBarType.success =>
      actionLabel != null
          ? const Duration(milliseconds: 3200)
          : const Duration(milliseconds: 2200),
    AppSnackBarType.info =>
      actionLabel != null
          ? const Duration(milliseconds: 3200)
          : const Duration(milliseconds: 2400),
    AppSnackBarType.error => const Duration(milliseconds: 3400),
  };

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => _TopToastBanner(
      message: message,
      type: type,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
      pose: pose,
      onDismissed: () {
        if (entry.mounted) {
          entry.remove();
        }
        if (identical(_activeToastEntry, entry)) {
          _activeToastEntry = null;
        }
      },
    ),
  );

  _activeToastEntry = entry;
  overlay.insert(entry);
}

class _TopToastBanner extends StatefulWidget {
  const _TopToastBanner({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
    this.actionLabel,
    this.onAction,
    this.pose,
  });

  final String message;
  final AppSnackBarType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onDismissed;

  /// Suri reaction shown in place of the type icon, for milestones.
  final SuriPose? pose;

  @override
  State<_TopToastBanner> createState() => _TopToastBannerState();
}

class _TopToastBannerState extends State<_TopToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  late final Animation<double> _scale;
  Timer? _dismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 190),
    );
    _slide = Tween<Offset>(begin: const Offset(0, -0.35), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeInCubic,
          ),
        );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );
    _scale = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeIn,
      ),
    );

    _controller.forward();
    _dismissTimer = Timer(widget.duration, _dismissNow);
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismissNow() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    _dismissTimer?.cancel();
    await _controller.reverse();
    if (mounted) {
      widget.onDismissed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, iconColor) = switch (widget.type) {
      AppSnackBarType.success => (AppIcons.check, const Color(0xFF4ADE80)),
      AppSnackBarType.error => (AppIcons.error, scheme.error),
      AppSnackBarType.info => (AppIcons.info, scheme.primary),
    };

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: _isDismissing,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: SlideTransition(
                  position: _slide,
                  child: FadeTransition(
                    opacity: _fade,
                    child: ScaleTransition(
                      scale: _scale,
                      child: GestureDetector(
                        onVerticalDragEnd: (details) {
                          if ((details.primaryVelocity ?? 0) < -120) {
                            _dismissNow();
                          }
                        },
                        onHorizontalDragEnd: (details) {
                          if ((details.primaryVelocity ?? 0).abs() > 150) {
                            _dismissNow();
                          }
                        },
                        child: Material(
                          color: Colors.transparent,
                          child: Container(
                            padding: widget.pose == null
                                ? const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 9,
                                  )
                                : const EdgeInsets.fromLTRB(6, 3, 13, 3),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppTheme.borderSubtle),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (widget.pose case final pose?)
                                  SuriIllustration(pose: pose, size: 40)
                                else
                                  Icon(icon, size: 17, color: iconColor),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    widget.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textPrimary,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                                if (widget.actionLabel != null &&
                                    widget.onAction != null) ...[
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () {
                                      final cb = widget.onAction;
                                      _dismissNow();
                                      cb?.call();
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: scheme.primary.withValues(
                                          alpha: 0.15,
                                        ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        widget.actionLabel!,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact inline pill button ("Desfazer") shown next to `+1` after incrementing progress.
class InlineUndoPill extends StatelessWidget {
  const InlineUndoPill({
    super.key,
    required this.onTap,
    this.height = 36,
    this.borderRadius = 10,
    this.compact = false,
    this.accentColor,
  });

  final VoidCallback onTap;
  final double height;
  final double borderRadius;
  final bool compact;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;
    final button = Material(
      color: accent.withValues(alpha: 0.14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: accent.withValues(alpha: 0.35)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: compact
            ? SizedBox(
                width: height,
                height: height,
                child: Icon(AppIcons.undo, size: 16, color: accent),
              )
            : ConstrainedBox(
                constraints: BoxConstraints(minHeight: height, maxWidth: 132),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(AppIcons.undo, size: 14.5, color: accent),
                        const SizedBox(width: 4),
                        Text(
                          context.l10n.undo,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: accent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );

    if (compact) {
      return Tooltip(message: context.l10n.undo, child: button);
    }
    return button;
  }
}

/// Animates an [InlineUndoPill] sliding in from the right alongside `+1`.
class InlineUndoSwitcher extends StatelessWidget {
  const InlineUndoSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.centerRight,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.28, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: child,
      ),
    );
  }
}
