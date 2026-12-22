import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sort_option_row.dart';
import 'package:anix/ui/core/widgets/sort_sheet_frame.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_section.dart';
import 'package:anix/ui/features/profile/views/widgets/settings_value_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Settings > Lists > Default order: a row per list with the order it opens
/// in; a tap opens the orders that list offers, as in My List's sort sheet.
class DefaultOrderSettingsView extends StatelessWidget {
  const DefaultOrderSettingsView({super.key, required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: AppTheme.amoledBlack,
      appBar: AppBar(
        title: Text(
          l10n.defaultOrder,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              SettingsSection(
                dividerIndent: 16,
                children: [
                  for (final status in ListSorts.configurable)
                    SettingsValueTile(
                      title: _listName(l10n, status),
                      value: viewModel.defaultSortFor(status).label(l10n),
                      onTap: () => _pick(context, status),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _listName(AppLocalizations l10n, MediaListStatus? status) =>
      status == null ? l10n.all : status.labelFor(l10n, viewModel.selectedType);

  void _pick(BuildContext context, MediaListStatus? status) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        final chosen = viewModel.defaultSortFor(status);
        return SortSheetFrame(
          title: l10n.defaultOrder,
          listName: _listName(l10n, status),
          children: [
            for (final option in ListSorts.optionsFor(status))
              SortOptionRow(
                option: option,
                selected: option == chosen,
                onTap: () {
                  HapticFeedback.selectionClick();
                  viewModel.setDefaultSort(status, option);
                  Navigator.of(sheetContext).pop();
                },
              ),
          ],
        );
      },
    );
  }
}
