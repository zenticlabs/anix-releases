import 'dart:async';

import 'package:anix/domain/models/anix_queue_item.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/anix_forum/view_models/anix_moderation_view_model.dart';
import 'package:anix/ui/features/anix_forum/views/anix_refuse_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/anix_team_answer_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_ban.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_notice_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_options_sheet.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_queue_card.dart';
import 'package:anix/ui/features/anix_forum/views/widgets/anix_queue_row.dart';
import 'package:flutter/material.dart';

/// Only for who speaks for AniX: what waits, one at a time, with what can be
/// done about it at the foot.
class AniXModerationView extends StatefulWidget {
  const AniXModerationView({super.key, required this.viewModel});

  final AniXModerationViewModel viewModel;

  @override
  State<AniXModerationView> createState() => _AniXModerationViewState();
}

class _AniXModerationViewState extends State<AniXModerationView> {
  AniXModerationViewModel get _vm => widget.viewModel;

  Future<void> _do(Future<void> Function() action, String done) async {
    try {
      await action();
      if (mounted) {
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

  Future<void> _answer(AniXQueueItem item) async {
    final l10n = context.l10n;
    final publishes = item.kind == AniXQueueKind.thread;
    final sent = await showAniXTeamAnswer(
      context,
      type: item.type,
      sendLabel: publishes ? l10n.aniXPublishAndAnswer : l10n.replySend,
      draft: _vm.draftFor(item),
      keepDraft: (text) => _vm.keepDraft(item, text),
      choices: publishes ? item.type.choices : const [],
      send: (text, progress) => _vm.answer(item, text, progress: progress),
    );
    if (!sent || !mounted) return;
    showAppSnackBar(
      context,
      l10n.aniXAnswerSent,
      type: AppSnackBarType.success,
    );
  }

  Future<void> _refuse(AniXQueueItem item) async {
    final choice = await showAniXRefuse(context);
    if (choice == null || !mounted) return;
    await _do(
      () => _vm.refuse(item, choice.refusal, note: choice.note),
      context.l10n.aniXRefusedDone,
    );
  }

  Future<void> _delete(AniXQueueItem item) async {
    final l10n = context.l10n;
    final confirmed = await showAniXNotice(
      context,
      title: l10n.aniXDeleteQuestion,
      message: item.postId == null
          ? l10n.aniXDeleteExplanation
          : l10n.aniXDeleteReplyExplanation,
      actionLabel: l10n.delete,
      canCancel: true,
    );
    if (!confirmed || !mounted) return;
    await _do(() => _vm.delete(item), l10n.aniXDeleted);
  }

  Future<void> _more() async {
    final l10n = context.l10n;
    final stops = await showAniXOptions<bool>(
      context,
      options: [
        (
          value: true,
          icon: AppIcons.logout,
          label: l10n.aniXStopModerating,
          hint: '',
        ),
      ],
    );
    if (stops != true || !mounted) return;
    final confirmed = await showAniXNotice(
      context,
      title: l10n.aniXStopModerating,
      message: l10n.aniXStopExplanation,
      actionLabel: l10n.aniXStop,
      canCancel: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await _vm.stopModerating();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, l10n.errorText(e), type: AppSnackBarType.error);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final l10n = context.l10n;
      final items = _vm.items;
      final current = _vm.current;
      return Scaffold(
        backgroundColor: AppTheme.amoledBlack,
        appBar: AppBar(
          backgroundColor: AppTheme.amoledBlack,
          title: Text(
            l10n.aniXModeration,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          actions: [
            if (items != null && items.isNotEmpty)
              Text(
                l10n.aniXWaitingCount(items.length),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
            IconButton(
              onPressed: _more,
              icon: const Icon(AppIcons.more),
              tooltip: l10n.aniXMoreOptions,
            ),
          ],
        ),
        bottomNavigationBar: current == null ? null : _foot(context, current),
        body: items == null || current == null
            ? _empty(context, hasLoaded: items != null)
            : _queue(context, current, items),
      );
    },
  );

  Widget _empty(BuildContext context, {required bool hasLoaded}) {
    final l10n = context.l10n;
    final error = _vm.error;
    if (error == null && !hasLoaded) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _vm.load,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: error != null
                ? ErrorEmptyState(
                    pose: SuriPose.forError(error),
                    title: l10n.forumLoadError,
                    message: l10n.errorText(error),
                    actionLabel: l10n.tryAgain,
                    onAction: _vm.load,
                  )
                : ErrorEmptyState(
                    pose: SuriPose.allCaughtUp,
                    title: l10n.aniXQueueEmptyTitle,
                    message: l10n.aniXQueueEmptyMessage,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _queue(
    BuildContext context,
    AniXQueueItem current,
    List<AniXQueueItem> items,
  ) => RefreshIndicator(
    onRefresh: _vm.load,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      children: [
        if (_vm.error case final error?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: InlineErrorBanner(
              error: error,
              showsSaved: true,
              onRetry: _vm.load,
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AniXQueueCard(
            key: ValueKey(current.key),
            item: current,
            onOpenUrl: (url) => unawaited(LinkRoutes.open(context, url)),
            // A thread that waits is all on the card.
            onOpen: current.kind == AniXQueueKind.thread
                ? null
                : () => AppRoutes.aniXThread(context, current.threadId),
          ),
        ),
        if (items.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 2),
            child: Text(
              context.l10n.aniXQueueNext,
              style: AppTheme.sectionTitleStyle,
            ),
          ),
        for (final item in items.skip(1))
          AniXQueueRow(
            key: ValueKey(item.key),
            item: item,
            onTap: () => _vm.pick(item),
          ),
      ],
    ),
  );

  Widget _foot(BuildContext context, AniXQueueItem item) {
    final l10n = context.l10n;
    Widget main(String label, VoidCallback onTap) => FilledButton(
      onPressed: _vm.isActing ? null : onTap,
      child: Text(label, textAlign: TextAlign.center),
    );
    Widget quiet(String label, VoidCallback onTap) => OutlinedButton(
      onPressed: _vm.isActing ? null : onTap,
      child: Text(label, textAlign: TextAlign.center),
    );
    Widget pair(Widget left, Widget right) => Row(
      spacing: 10,
      children: [
        Expanded(child: left),
        Expanded(child: right),
      ],
    );
    void approve() => _do(() => _vm.approve(item), l10n.aniXPublished);
    final refuse = quiet(l10n.aniXRefuse, () => _refuse(item));
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: switch (item.kind) {
            AniXQueueKind.thread => [
              main(l10n.aniXApproveAndAnswer, () => _answer(item)),
              pair(refuse, quiet(l10n.aniXApproveOnly, approve)),
            ],
            AniXQueueKind.post => [
              pair(refuse, main(l10n.aniXApprove, approve)),
            ],
            AniXQueueKind.message => [
              pair(
                quiet(l10n.aniXLater, _vm.putOff),
                main(l10n.reply, () => _answer(item)),
              ),
              quiet(
                l10n.aniXNoAnswerNeeded,
                () => _do(() => _vm.markHandled(item), l10n.aniXSaved),
              ),
            ],
            AniXQueueKind.reportedThread || AniXQueueKind.reportedPost => [
              pair(
                quiet(
                  l10n.aniXKeep,
                  () => _do(() => _vm.keep(item), l10n.aniXKept),
                ),
                main(l10n.delete, () => _delete(item)),
              ),
              quiet(
                l10n.aniXDeleteAndBan,
                () => banFromAniX(
                  context,
                  ban: () => _vm.ban(item),
                  unban: _vm.unban,
                ),
              ),
            ],
          },
        ),
      ),
    );
  }
}
