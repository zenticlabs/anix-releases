import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/feed/view_models/user_search_view_model.dart';
import 'package:flutter/material.dart';

class UserSearchSheet extends StatefulWidget {
  const UserSearchSheet({
    super.key,
    required this.viewModel,
    required this.onSelectProfile,
    required this.onSelectCompare,
  });

  /// Owned by `AppRoutes.userSearch`, not disposed here.
  final UserSearchViewModel viewModel;
  final ValueChanged<String> onSelectProfile;
  final ValueChanged<String> onSelectCompare;

  @override
  State<UserSearchSheet> createState() => _UserSearchSheetState();
}

class _UserSearchSheetState extends State<UserSearchSheet> {
  final _controller = TextEditingController();

  UserSearchViewModel get _vm => widget.viewModel;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openExact(String raw) {
    final cleaned = UserSearchViewModel.cleanUsername(raw);
    if (cleaned.isEmpty) return;
    Navigator.of(context).pop();
    widget.onSelectProfile(cleaned);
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
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 14),
            Text(
              context.l10n.searchUsersTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: _vm.onQueryChanged,
              onSubmitted: _openExact,
              decoration: InputDecoration(
                hintText: context.l10n.searchUsersHint,
                prefixIcon: const Icon(AppIcons.search),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      onPressed: () {
                        _controller.clear();
                        _vm.onQueryChanged('');
                      },
                      icon: const Icon(AppIcons.close, size: 18),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_vm.isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_vm.error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      context.l10n.errorText(_vm.error!),
                      style: TextStyle(color: scheme.error, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _vm.search,
                      child: Text(context.l10n.tryAgain),
                    ),
                  ],
                ),
              )
            else if (_controller.text.trim().isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    context.l10n.searchUsersIntro,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              )
            else if (_vm.results.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    context.l10n.noUsersFound,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _vm.results.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final u = _vm.results[index];
                    final isMe = _vm.isViewer(u);
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        widget.onSelectProfile(u.name);
                      },
                      leading: ClipOval(
                        child: MediaCover(
                          imageUrl: u.avatarUrl,
                          width: 44,
                          height: 44,
                          borderRadius: 22,
                        ),
                      ),
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              u.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          if (isMe || u.isFollowing) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isMe ? scheme.secondary : scheme.primary)
                                        .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isMe
                                    ? context.l10n.you
                                    : context.l10n.following,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: isMe
                                      ? scheme.secondary
                                      : scheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: u.animeCount != null
                          ? Text(
                              context.l10n.animeOnListCount(u.animeCount!),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            )
                          : null,
                      trailing: isMe
                          ? null
                          : IconButton(
                              tooltip: context.l10n.compare,
                              icon: Icon(
                                AppIcons.compare,
                                color: scheme.secondary,
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                                widget.onSelectCompare(u.name);
                              },
                            ),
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
