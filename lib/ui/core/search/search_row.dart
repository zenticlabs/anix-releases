import 'package:anix/ui/core/search/search_filter_button.dart';
import 'package:anix/ui/core/search/search_pill.dart';
import 'package:flutter/material.dart';

/// The search above a list: the pill and a round button for sort and filters.
class SearchRow extends StatelessWidget {
  const SearchRow({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hintText,
    required this.onChanged,
    this.onClear,
    this.onSubmitted,
    this.onTapOutside,
    required this.filterCount,
    required this.onFilters,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTapOutside;
  final int filterCount;
  final VoidCallback onFilters;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SearchPill(
            controller: controller,
            focusNode: focusNode,
            hintText: hintText,
            onChanged: onChanged,
            onClear: onClear,
            onSubmitted: onSubmitted,
            onTapOutside: onTapOutside,
          ),
        ),
        const SizedBox(width: 8),
        SearchFilterButton(count: filterCount, onPressed: onFilters),
      ],
    );
  }
}
