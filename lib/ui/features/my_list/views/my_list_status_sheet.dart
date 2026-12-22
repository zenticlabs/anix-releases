import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Picks which list My List shows: a status (Rewatching only when it has
/// titles), one of the user's own AniList lists, or all of them.
Future<void> showListStatusSheet({
  required BuildContext context,
  required MyListViewModel viewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ListStatusSheet(viewModel: viewModel),
  );
}

const _statuses = [
  MediaListStatus.current,
  MediaListStatus.repeating,
  MediaListStatus.completed,
  MediaListStatus.paused,
  MediaListStatus.dropped,
  MediaListStatus.planning,
];

class _ListStatusSheet extends StatelessWidget {
  const _ListStatusSheet({required this.viewModel});

  final MyListViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final vm = viewModel;
    final l10n = context.l10n;
    final ownLists = vm.customListCounts;

    void pick(VoidCallback select) {
      HapticFeedback.selectionClick();
      select();
      Navigator.of(context).pop();
    }

    Widget statusRow(MediaListStatus? status) => _OptionRow(
      icon: listStatusIcon(status),
      label: status == null ? l10n.all : status.labelFor(l10n, vm.selectedType),
      count: vm.countForStatus(status),
      selected: vm.customList == null && vm.selectedStatus == status,
      onTap: () => pick(() => vm.setSelectedStatus(status)),
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.84,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetDragHandle(),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.listOfStatus(vm.selectedType.label(l10n)),
                        style: const TextStyle(
                          fontSize: 17.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      l10n.titlesCount(vm.allEntries.length),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textMuted,
                        fontFeatures: AppTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              for (final status in _statuses)
                if (status != MediaListStatus.repeating ||
                    vm.countForStatus(status) > 0)
                  statusRow(status),
              if (ownLists.isNotEmpty) ...[
                const Divider(height: 17),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  child: Text(
                    l10n.yourLists.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ),
                for (final MapEntry(key: name, value: count)
                    in ownLists.entries)
                  _OptionRow(
                    icon: AppIcons.customList,
                    label: name,
                    count: count,
                    selected: vm.customList == name,
                    onTap: () => pick(() => vm.selectCustomList(name)),
                  ),
              ],
              const Divider(height: 17),
              statusRow(null),
            ],
          ),
        ),
      ),
    );
  }
}

/// One choice: icon, name and count; the chosen one tinted.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Material(
      color: selected ? primary.withValues(alpha: 0.14) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? primary : AppTheme.textSecondary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: selected
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? primary : AppTheme.textMuted,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
