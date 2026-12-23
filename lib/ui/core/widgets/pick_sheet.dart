import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:flutter/material.dart';

/// How a [PickRow] reads: not picked, picked (tinted, a check) or left out
/// (struck through, a minus).
enum PickMark { none, picked, excluded }

/// The frame of the pick sheets ([ChoiceField], [MultiPickField]): handle,
/// title with an optional action, a search box when [onSearch] is given, an
/// optional hint, the rows and an optional bottom button.
class PickSheetFrame extends StatefulWidget {
  const PickSheetFrame({
    super.key,
    required this.title,
    required this.itemCount,
    required this.itemBuilder,
    this.titleAction,
    this.onSearch,
    this.searchHint,
    this.hint,
    this.bottom,
    this.initialIndex = 0,
  });

  final String title;
  final Widget? titleAction;
  final ValueChanged<String>? onSearch;
  final String? searchHint;
  final String? hint;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final Widget? bottom;

  /// Row brought into view when the sheet opens (the current choice).
  final int initialIndex;

  /// Beyond this many options a sheet gets a search box.
  static const searchFrom = 9;

  static const _rowExtent = 50.0;

  @override
  State<PickSheetFrame> createState() => _PickSheetFrameState();
}

class _PickSheetFrameState extends State<PickSheetFrame> {
  late final _scroll = ScrollController(
    initialScrollOffset:
        (widget.initialIndex - 2).clamp(0, widget.itemCount) *
        PickSheetFrame._rowExtent,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PickSheetFrame(
      :title,
      :titleAction,
      :onSearch,
      :searchHint,
      :hint,
      :itemCount,
      :itemBuilder,
      :bottom,
    ) = widget;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.84,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const SheetDragHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
                child: ConstrainedBox(
                  // As tall as the action, which comes and goes.
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      ?titleAction,
                    ],
                  ),
                ),
              ),
              if (onSearch != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    onChanged: onSearch,
                    decoration: InputDecoration(
                      hintText: searchHint,
                      prefixIcon: const Icon(AppIcons.search, size: 20),
                      isDense: true,
                    ),
                  ),
                ),
              if (hint != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
                  child: Text(
                    hint,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
              Flexible(
                child: itemCount == 0
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          context.l10n.noResults,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textMuted),
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                        itemCount: itemCount,
                        // Picked rows side by side don't touch.
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: itemBuilder(context, index),
                        ),
                      ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: bottom,
                )
              else
                const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

/// One option of a pick sheet: its label, an optional count and its mark.
class PickRow extends StatelessWidget {
  const PickRow({
    super.key,
    required this.label,
    required this.mark,
    required this.onTap,
    this.count,
    this.excludedHint,
  });

  final String label;
  final PickMark mark;
  final VoidCallback onTap;
  final int? count;

  /// Read by screen readers when the option is left out.
  final String? excludedHint;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final picked = mark == PickMark.picked;
    final excluded = mark == PickMark.excluded;
    return Semantics(
      selected: picked,
      hint: excluded ? excludedHint : null,
      child: Material(
        color: picked ? primary.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: picked ? FontWeight.w700 : FontWeight.w600,
                        color: excluded
                            ? AppTheme.textMuted
                            : picked
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                        decoration: excluded
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: AppTheme.textMuted,
                      ),
                    ),
                  ),
                  if (count != null) ...[
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: picked ? primary : AppTheme.textMuted,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Icon(
                    switch (mark) {
                      PickMark.picked => AppIcons.radioOn,
                      PickMark.excluded => AppIcons.minusCircleFilled,
                      PickMark.none => AppIcons.radioOff2,
                    },
                    size: 20,
                    color: picked ? primary : AppTheme.textMuted,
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
