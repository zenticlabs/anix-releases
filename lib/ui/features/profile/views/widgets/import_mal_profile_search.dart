import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/features/profile/view_models/import_mal_view_model.dart';
import 'package:flutter/material.dart';

/// The "MAL profile" tab before a profile is loaded: the username field,
/// the search button and what the lookup is doing.
class ImportMalProfileSearch extends StatelessWidget {
  const ImportMalProfileSearch({
    super.key,
    required this.viewModel,
    required this.usernameController,
    required this.onSearch,
  });

  final ImportMalViewModel viewModel;
  final TextEditingController usernameController;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: usernameController,
                enabled: !vm.isLoadingSource,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => onSearch(),
                decoration: InputDecoration(
                  hintText: l10n.malUserHint,
                  prefixIcon: const Icon(AppIcons.mention, size: 18),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: vm.isLoadingSource ? null : onSearch,
              child: vm.isLoadingSource
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.search),
            ),
          ],
        ),
        if (vm.isLoadingSource && vm.sourceStatus != null) ...[
          const SizedBox(height: 10),
          Text(
            l10n.malImportStep(vm.sourceStatus!),
            style: const TextStyle(
              fontSize: 12.5,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
