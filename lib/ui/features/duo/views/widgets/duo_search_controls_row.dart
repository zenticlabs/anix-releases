import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Search field + filter button above a Duo list.
class DuoSearchControlsRow extends StatelessWidget {
  const DuoSearchControlsRow({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onQueryChanged,
    required this.hasActiveFilters,
    required this.onTapFilter,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onQueryChanged;
  final bool hasActiveFilters;
  final VoidCallback onTapFilter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _DuoSearchField(
            controller: controller,
            hintText: hintText,
            onChanged: onQueryChanged,
          ),
        ),
        const SizedBox(width: 8),
        const SizedBox(width: 8),
        InkWell(
          onTap: onTapFilter,
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: hasActiveFilters
                      ? scheme.primary.withValues(alpha: 0.16)
                      : AppTheme.surfaceElevated,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  AppIcons.filters,
                  size: 20,
                  color: hasActiveFilters
                      ? scheme.primary
                      : AppTheme.textPrimary,
                ),
              ),
              if (hasActiveFilters)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.amoledBlack,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DuoSearchField extends StatelessWidget {
  const _DuoSearchField({
    required this.controller,
    required this.hintText,
    required this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(AppIcons.search, size: 20),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              onPressed: () {
                controller.clear();
                onChanged('');
              },
              icon: const Icon(AppIcons.close, size: 18),
            );
          },
        ),
      ),
    );
  }
}
