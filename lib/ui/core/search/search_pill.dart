import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// The app's search: one borderless pill with the field and a button that
/// clears it.
class SearchPill extends StatefulWidget {
  const SearchPill({
    super.key,
    this.controller,
    this.focusNode,
    required this.hintText,
    required this.onChanged,
    this.onClear,
    this.onSubmitted,
    this.onTapOutside,
    this.autofocus = false,
    this.onSheet = false,
    this.color,
  });

  /// Without one the pill keeps its own.
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String> onChanged;

  /// After the clear button emptied the field; by default [onChanged] with ''.
  final VoidCallback? onClear;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTapOutside;
  final bool autofocus;

  /// Lighter, to stand out from a sheet.
  final bool onSheet;

  /// In place of the usual ones, on the pages of the redesign.
  final Color? color;

  static const double height = 52;

  @override
  State<SearchPill> createState() => _SearchPillState();
}

class _SearchPillState extends State<SearchPill> {
  TextEditingController? _own;

  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    final onClear = widget.onClear;
    onClear == null ? widget.onChanged('') : onClear();
  }

  @override
  Widget build(BuildContext context) {
    final onTapOutside = widget.onTapOutside;
    return Material(
      color:
          widget.color ??
          (widget.onSheet ? AppTheme.surfaceCard : AppTheme.surfaceElevated),
      borderRadius: BorderRadius.circular(SearchPill.height / 2),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: SearchPill.height),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: widget.focusNode,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                onTapOutside: onTapOutside == null
                    ? null
                    : (_) => onTapOutside(),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintMaxLines: 1,
                  prefixIcon: const Icon(
                    AppIcons.search,
                    size: 20,
                    color: AppTheme.textSecondary,
                  ),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox(width: 4)
                  : IconButton(
                      onPressed: _clear,
                      tooltip: context.l10n.clearSearch,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(
                        AppIcons.close,
                        size: 18,
                        color: AppTheme.textSecondary,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
