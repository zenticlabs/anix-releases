import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_sort_menu_button.dart';
import 'package:flutter/material.dart';

/// Searches the list being shown, with a button to clear it and, at the
/// end, the sort menu.
class MyListSearchField extends StatelessWidget {
  const MyListSearchField({
    super.key,
    required this.controller,
    required this.viewModel,
  });

  final TextEditingController controller;
  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: viewModel.setFilterQuery,
    decoration: InputDecoration(
      hintText: viewModel.selectedType == MediaType.anime
          ? context.l10n.searchAnimeHint
          : context.l10n.searchMangaHint,
      prefixIcon: const Icon(AppIcons.search, size: 20),
      suffixIcon: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          final clear = value.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    controller.clear();
                    viewModel.setFilterQuery('');
                  },
                  icon: const Icon(AppIcons.close, size: 18),
                  tooltip: context.l10n.clearSearch,
                );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ?clear,
              Container(width: 1, height: 22, color: AppTheme.borderSubtle),
              MyListSortMenuButton(viewModel: viewModel),
            ],
          );
        },
      ),
      isDense: true,
    ),
  );
}
