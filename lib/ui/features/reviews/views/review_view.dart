import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_review.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/routing/link_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/reviews/view_models/review_view_model.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_author.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_block_view.dart';
import 'package:anix/ui/features/reviews/views/widgets/review_vote_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A review to read, with the viewer's vote at its end.
class ReviewView extends StatefulWidget {
  const ReviewView({super.key, required this.viewModel, required this.media});

  final ReviewViewModel viewModel;
  final Media media;

  @override
  State<ReviewView> createState() => _ReviewViewState();
}

class _ReviewViewState extends State<ReviewView> {
  final Set<int> _revealed = {};

  Future<void> _vote(ReviewVote vote) async {
    if (!widget.viewModel.isSignedIn) {
      showAppSnackBar(context, context.l10n.signInToVote);
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    try {
      await widget.viewModel.vote(vote);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  void _openUrl(String url) => unawaited(LinkRoutes.open(context, url));

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final l10n = context.l10n;
        final vm = widget.viewModel;
        final review = vm.review;
        final siteUrl = review.siteUrl ?? '';
        final hasAuthor = review.user.name.isNotEmpty;
        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          appBar: AppBar(
            backgroundColor: AppTheme.amoledBlack,
            title: Text(
              widget.media.title.userPreferred,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            actions: [
              if (siteUrl.isNotEmpty)
                IconButton(
                  onPressed: () => openExternalLink(context, siteUrl),
                  icon: const Icon(AppIcons.openExternal),
                  tooltip: l10n.openOnAniList,
                ),
            ],
          ),
          body: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
                sliver: SliverList.list(
                  children: [
                    Text(
                      review.summary,
                      style: AppTheme.tabTitleStyle.copyWith(height: 1.3),
                    ),
                    const SizedBox(height: 14),
                    ReviewAuthor(
                      review: review,
                      onTap: hasAuthor
                          ? () =>
                                AppRoutes.userProfile(context, review.user.name)
                          : null,
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppTheme.borderSubtle),
                  ],
                ),
              ),
              if (vm.hasText) ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  sliver: SliverList.builder(
                    itemCount: review.blocks.length,
                    itemBuilder: (context, index) => ReviewBlockView(
                      block: review.blocks[index],
                      revealed: _revealed,
                      onReveal: (spoiler) =>
                          setState(() => _revealed.add(spoiler)),
                      onOpenUrl: _openUrl,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
                      child: Column(
                        children: [
                          const Divider(
                            height: 1,
                            color: AppTheme.borderSubtle,
                          ),
                          const SizedBox(height: 14),
                          ReviewVoteBar(
                            review: review,
                            onVote: vm.isOwn ? null : _vote,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ] else if (vm.error case final error?)
                SliverToBoxAdapter(
                  child: ErrorEmptyState(
                    pose: SuriPose.forError(error),
                    title: l10n.reviewLoadError,
                    message: l10n.errorText(error),
                    actionLabel: l10n.tryAgain,
                    onAction: vm.load,
                  ),
                )
              else
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
