import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/active_filter_pill.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A pill for each active filter, then "Clear all".
class MyListActiveFilters extends StatelessWidget {
  const MyListActiveFilters({super.key, required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final vm = viewModel;
    return SizedBox(
      height: 32,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          if (vm.quickFilter != ListQuickFilter.all) ...[
            ActiveFilterPill(
              label: vm.quickFilter.label(context.l10n),
              color: scheme.primary,
              onRemove: () {
                HapticFeedback.selectionClick();
                vm.setQuickFilter(ListQuickFilter.all);
              },
            ),
            const SizedBox(width: 6),
          ],
          if (vm.formatFilter != null) ...[
            ActiveFilterPill(
              label: mediaFormatLabel(
                context.l10n,
                vm.formatFilter!,
                fallbackType: vm.selectedType,
              ),
              color: scheme.primary,
              onRemove: () {
                HapticFeedback.selectionClick();
                vm.clearFormatFilter();
              },
            ),
            const SizedBox(width: 6),
          ],
          for (final genre in vm.genreFilters) ...[
            ActiveFilterPill(
              label: genre,
              color: scheme.secondary,
              onRemove: () {
                HapticFeedback.selectionClick();
                vm.removeGenreFilter(genre);
              },
            ),
            const SizedBox(width: 6),
          ],
          for (final genre in vm.excludedGenres) ...[
            ActiveFilterPill(
              label: context.l10n.withoutGenre(genre),
              color: scheme.secondary,
              onRemove: () {
                HapticFeedback.selectionClick();
                vm.removeExcludedGenre(genre);
              },
            ),
            const SizedBox(width: 6),
          ],
          ActionChip(
            label: Text(context.l10n.clearAll),
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            labelStyle: const TextStyle(
              fontSize: 11.5,
              color: AppTheme.textSecondary,
            ),
            onPressed: () {
              HapticFeedback.selectionClick();
              vm.clearFilters();
            },
          ),
        ],
      ),
    );
  }
}
