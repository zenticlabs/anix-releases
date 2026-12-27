import 'dart:async';

import 'package:anix/domain/models/anix_thread.dart';
import 'package:anix/domain/models/social_user.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/author_line.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_mine_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_thread_row.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_write_button.dart';
import 'package:anix/ui/features/forum/views/widgets/forum_date.dart';
import 'package:flutter/material.dart';

/// What this phone wrote in AniX's forum, public and private, who it blocked
/// there, and the way to erase it all.
class AniXMineView extends StatefulWidget {
  const AniXMineView({super.key, required this.viewModel});

  final AniXMineViewModel viewModel;

  @override
  State<AniXMineView> createState() => _AniXMineViewState();
}

class _AniXMineViewState extends State<AniXMineView> {
  AniXMineViewModel get _vm => widget.viewModel;

  void _write() => unawaited(AppRoutes.writeToAniX(context));

  Future<void> _try(Future<void> Function() action, {String done = ''}) async {
    try {
      await action();
      if (mounted && done.isNotEmpty) {
        showAppSnackBar(context, done, type: AppSnackBarType.success);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  Future<void> _erase() async {
    final l10n = context.l10n;
    final confirmed = await showAniXNotice(
      context,
      title: l10n.aniXEraseQuestion,
      message: l10n.aniXEraseExplanation,
      actionLabel: l10n.delete,
      canCancel: true,
    );
    if (confirmed && mounted) await _try(_vm.eraseAll, done: l10n.aniXErased);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.amoledBlack,
    appBar: AppBar(
      backgroundColor: AppTheme.amoledBlack,
      title: Text(
        context.l10n.aniXMine,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    body: ListenableBuilder(
      listenable: _vm,
      builder: (context, _) =>
          RefreshIndicator(onRefresh: _vm.load, child: _body(context)),
    ),
  );

  Widget _body(BuildContext context) {
    final l10n = context.l10n;
    final threads = _vm.threads;
    final error = _vm.error;
    if (threads == null) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: error == null
                ? const Center(child: CircularProgressIndicator())
                : ErrorEmptyState(
                    pose: SuriPose.forError(error),
                    title: l10n.forumLoadError,
                    message: l10n.errorText(error),
                    actionLabel: l10n.tryAgain,
                    onAction: _vm.load,
                  ),
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: InlineErrorBanner(
              error: error,
              showsSaved: true,
              onRetry: _vm.load,
            ),
          ),
        if (threads.isEmpty)
          ErrorEmptyState(
            pose: SuriPose.searchNoResults,
            title: l10n.aniXMineEmptyTitle,
            message: l10n.aniXMineEmptyMessage,
            actionLabel: l10n.aniXWrite,
            actionIcon: AppIcons.edit,
            onAction: _write,
          )
        else ...[
          AniXWriteLine(
            text: l10n.aniXMineOnlyHere,
            label: l10n.aniXWrite,
            onWrite: _write,
          ),
          for (final thread in threads) ...[
            _row(context, thread),
            const Divider(
              height: 1,
              indent: 16,
              endIndent: 16,
              color: AppTheme.borderSubtle,
            ),
          ],
        ],
        if (_vm.blocked.isNotEmpty) ..._blocked(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 14, 4, 0),
          child: Align(
            alignment: threads.isEmpty
                ? Alignment.center
                : Alignment.centerLeft,
            child: TextButton(
              onPressed: _vm.isErasing ? null : _erase,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textSecondary,
              ),
              child: Text(l10n.aniXErase),
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(BuildContext context, AniXThread thread) {
    final l10n = context.l10n;
    return AniXThreadRow(
      key: ValueKey(thread.id),
      thread: thread,
      kind: [
        thread.kindLabel(l10n),
        forumDate(l10n, thread.createdAt),
      ].where((text) => text.isNotEmpty).join(', '),
      newLabel: thread.isUnread ? l10n.aniXNewAnswer : null,
      onTap: () => AppRoutes.aniXThread(context, thread.id, thread: thread),
    );
  }

  List<Widget> _blocked(BuildContext context) => [
    Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 6),
      child: Text(
        context.l10n.aniXBlockedPeople,
        style: AppTheme.sectionTitleStyle,
      ),
    ),
    for (final block in _vm.blocked)
      Padding(
        key: ValueKey('block_${block.id}'),
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        child: AuthorLine(
          user: SocialUserSummary(
            id: 0,
            name: block.name,
            avatarUrl: block.avatarUrl,
          ),
          date: '',
          trailing: TextButton(
            onPressed: () => _try(() => _vm.unblock(block)),
            child: Text(context.l10n.aniXUnblock),
          ),
        ),
      ),
  ];
}
