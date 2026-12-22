import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/filter_sheet_scaffold.dart';
import 'package:flutter/material.dart';

/// Edits the advanced scoring categories: rename, remove, add. Returns the
/// new names (blank ones dropped), or null when dismissed.
Future<List<String>?> showScoringCategoriesSheet(
  BuildContext context, {
  required List<String> categories,
}) {
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ScoringCategoriesSheet(categories: categories),
  );
}

class ScoringCategoriesSheet extends StatefulWidget {
  const ScoringCategoriesSheet({super.key, required this.categories});

  final List<String> categories;

  /// AniList's limit of characters in a category name.
  static const maxLength = 30;

  @override
  State<ScoringCategoriesSheet> createState() => _ScoringCategoriesSheetState();
}

class _ScoringCategoriesSheetState extends State<ScoringCategoriesSheet> {
  late final List<TextEditingController> _fields = [
    for (final name in widget.categories) TextEditingController(text: name),
  ];

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  void _add() => setState(() => _fields.add(TextEditingController()));

  void _remove(int index) => setState(() => _fields.removeAt(index).dispose());

  void _save() {
    final names = <String>[];
    for (final field in _fields) {
      final name = field.text.trim();
      if (name.isNotEmpty && !names.contains(name)) names.add(name);
    }
    Navigator.of(context).pop(names);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FilterSheetScaffold(
        title: l10n.scoringCategories,
        applyLabel: l10n.save,
        onApply: _save,
        children: [
          for (var i = 0; i < _fields.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _fields[i],
                      maxLength: ScoringCategoriesSheet.maxLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.categoryName,
                        counterText: '',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.removeCategory(_fields[i].text),
                    onPressed: () => _remove(i),
                    icon: const Icon(
                      AppIcons.delete,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _add,
              icon: const Icon(AppIcons.add, size: 18),
              label: Text(l10n.addCategory),
            ),
          ),
        ],
      ),
    );
  }
}
