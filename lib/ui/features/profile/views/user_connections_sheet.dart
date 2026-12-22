import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/profile/view_models/user_connections_view_model.dart';
import 'package:flutter/material.dart';

class UserConnectionsSheet extends StatefulWidget {
  const UserConnectionsSheet({
    super.key,
    required this.viewModel,
    required this.username,
    required this.followersCount,
    required this.followingCount,
    required this.onSelectProfile,
    required this.onSelectCompare,
  });

  /// Owned by `AppRoutes.userConnections`, not disposed here.
  final UserConnectionsViewModel viewModel;
  final String username;
  final int followersCount;
  final int followingCount;
  final ValueChanged<String> onSelectProfile;
  final ValueChanged<String> onSelectCompare;

  @override
  State<UserConnectionsSheet> createState() => _UserConnectionsSheetState();
}

class _UserConnectionsSheetState extends State<UserConnectionsSheet> {
  UserConnectionsViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _vm,
      builder: (context, _) => _buildSheet(context),
    );
  }

  Widget _buildSheet(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = _vm.items;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.76,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 12),
            Text(
              context.l10n.connectionsTitle(widget.username),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.surfaceBase,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _TabPill(
                    label: context.l10n.followersCount(widget.followersCount),
                    selected: _vm.showFollowers,
                    onTap: () => _vm.switchMode(true),
                  ),
                  _TabPill(
                    label: context.l10n.followingCount(widget.followingCount),
                    selected: !_vm.showFollowers,
                    onTap: () => _vm.switchMode(false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: Builder(
                builder: (_) {
                  if (_vm.isLoading && items.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (_vm.error != null && items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.l10n.errorText(_vm.error!),
                            textAlign: TextAlign.center,
                            style: TextStyle(color: scheme.error),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton(
                            onPressed: _vm.loadNextPage,
                            child: Text(context.l10n.tryAgain),
                          ),
                        ],
                      ),
                    );
                  }
                  if (items.isEmpty) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Text(
                        context.l10n.noUsersFound,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    );
                  }

                  final showFooter = _vm.hasMore || _vm.error != null;
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length + (showFooter ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      if (index >= items.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_vm.error != null) ...[
                                Text(
                                  context.l10n.errorText(_vm.error!),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.error,
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                              if (_vm.hasMore)
                                OutlinedButton(
                                  onPressed: _vm.isLoading
                                      ? null
                                      : _vm.loadNextPage,
                                  child: _vm.isLoading
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(
                                          _vm.error != null
                                              ? context.l10n.tryLoadMore
                                              : context.l10n.loadMore,
                                        ),
                                ),
                            ],
                          ),
                        );
                      }

                      final user = items[index];
                      return InkWell(
                        onTap: () {
                          Navigator.of(context).pop();
                          widget.onSelectProfile(user.name);
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              ClipOval(
                                child: MediaCover(
                                  imageUrl: user.avatarUrl,
                                  width: 40,
                                  height: 40,
                                  borderRadius: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  user.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  widget.onSelectCompare(user.name);
                                },
                                icon: Icon(
                                  AppIcons.compare,
                                  size: 20,
                                  color: scheme.primary,
                                ),
                                tooltip: context.l10n.compare,
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.20)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? scheme.primary : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
