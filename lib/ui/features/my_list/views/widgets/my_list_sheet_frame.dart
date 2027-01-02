import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:flutter/material.dart';

/// Opens a sheet of the list, on the list's own ground and darkened
/// behind so that its edge shows.
Future<T?> showMyListSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: HorizonColors.page,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: builder,
    );

/// What the sheets of the list share: the handle, a header with the
/// way out, and pages that open inside the same sheet, as tall as each one is.
class MyListSheetFrame extends StatelessWidget {
  const MyListSheetFrame({
    super.key,
    required this.page,
    required this.title,
    this.onBack,
    this.heading,
    this.action,
    required this.child,
    this.footer,
  });

  /// Tells one page from another: the next one slides in.
  final Object page;
  final String title;

  /// Null on the first page, which the system's back closes.
  final VoidCallback? onBack;

  /// In place of [title].
  final Widget? heading;

  /// Before the way out.
  final Widget? action;
  final Widget child;
  final Widget? footer;

  static const double margin = 20;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: HorizonColors.accent,
            onPrimary: HorizonColors.page,
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: AnimatedSize(
              duration: AppMotion.of(
                context,
                const Duration(milliseconds: 280),
              ),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  const SheetDragHandle(),
                  _header(context),
                  Flexible(child: _pageIn(context)),
                  ?footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(onBack == null ? margin : 6, 8, 6, 4),
      child: Row(
        children: [
          if (onBack != null)
            IconButton(
              onPressed: onBack,
              tooltip: l10n.back,
              icon: const Icon(AppIcons.chevronLeft, color: HorizonColors.text),
            ),
          Expanded(
            child:
                heading ??
                // Smaller rather than cut, in large text.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    title,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 21,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: HorizonColors.text,
                    ),
                  ),
                ),
          ),
          ?action,
          IconButton(
            // Not a `maybePop`, which would only leave the page inside.
            onPressed: () => Navigator.of(context).pop(),
            tooltip: l10n.close,
            icon: const MyListIcon(
              MyListGlyph.close,
              color: HorizonColors.textSoft,
            ),
          ),
        ],
      ),
    );
  }

  /// A page comes in from the side it is on.
  Widget _pageIn(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(page),
    tween: Tween(begin: 0, end: 1),
    duration: AppMotion.of(context, const Duration(milliseconds: 240)),
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset((onBack == null ? -24 : 24) * (1 - t), 0),
        child: child,
      ),
    ),
    child: child,
  );
}
