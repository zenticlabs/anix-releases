import 'dart:async';

import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/theme/dynamic_color_utils.dart';
import 'package:anix/ui/core/utils/open_external_link.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/staggered_entrance.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/media_detail/view_models/media_detail_view_model.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_app_bar.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_following_section.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_genre_chips.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_header.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_related_content.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_streaming_links.dart';
import 'package:anix/ui/features/media_detail/views/widgets/media_detail_synopsis.dart';
import 'package:anix/ui/features/my_list/view_models/list_milestone_watch.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/view_models/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MediaDetailView extends StatefulWidget {
  const MediaDetailView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.myListViewModel,
    required this.profileViewModel,
    this.coverHeroTag,
  });

  /// Owned by the route (`AppRoutes.mediaDetail`), not disposed here.
  final MediaDetailViewModel viewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;
  final ProfileViewModel profileViewModel;

  /// The cover this screen was opened from, which flies into the header.
  final Object? coverHeroTag;

  @override
  State<MediaDetailView> createState() => _MediaDetailViewState();
}

class _MediaDetailViewState extends State<MediaDetailView> {
  late final MediaDetailViewModel _viewModel;
  bool _isQuickIncrementing = false;
  MediaListEntry? _undoBaseline;
  Timer? _undoTimer;

  /// The route's open transition, watched until it ends.
  Animation<double>? _routeAnimation;

  /// Whether the open transition is over. The related content (four
  /// horizontal lists of cards) waits for it: building it in the
  /// transition's first frames, when cached details arrive, cost a
  /// ~30 ms frame.
  bool _routeSettled = false;

  /// When [_routeSettled] turned true, so the related content fades in.
  DateTime _settledAt = DateTime(0);

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel..loadDetails();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _watchRoute();
  }

  void _watchRoute({bool afterFrame = false}) {
    if (!mounted || _routeSettled || _routeAnimation != null) return;
    final route = ModalRoute.of(context);
    // The hero pass builds the route offstage first, where its animation
    // reads as complete: decide once it is on stage. Going on stage does
    // not notify dependents, so check again on the next frame.
    if (route != null && route.offstage) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _watchRoute(afterFrame: true),
      );
      return;
    }
    final animation = route?.animation;
    if (animation == null || animation.isCompleted) {
      // During didChangeDependencies the build that follows shows it.
      if (afterFrame) {
        setState(() => _routeSettled = true);
      } else {
        _routeSettled = true;
      }
      return;
    }
    _routeAnimation = animation..addStatusListener(_onRouteStatus);
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _routeAnimation = null;
    if (!mounted) return;
    setState(() {
      _routeSettled = true;
      _settledAt = DateTime.now();
    });
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _undoTimer?.cancel();
    super.dispose();
  }

  void _openOtherMedia(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    AppRoutes.userProfile(context, username);
  }

  Future<void> _openEditSheet(Media media, MediaListEntry? existing) async {
    if (!widget.authViewModel.session.isAuthenticated) {
      showAppSnackBar(context, context.l10n.signInToEditList);
      return;
    }

    await AppRoutes.editEntry(context, media: media, existingEntry: existing);
  }

  void _armInlineUndo(MediaListEntry previous) {
    _undoBaseline ??= previous;
    _undoTimer?.cancel();
    _undoTimer = Timer(const Duration(milliseconds: 3500), () {
      if (!mounted) return;
      setState(() => _undoBaseline = null);
    });
    if (mounted) setState(() {});
  }

  void _clearInlineUndo() {
    _undoTimer?.cancel();
    _undoTimer = null;
    if (_undoBaseline != null && mounted) {
      setState(() => _undoBaseline = null);
    } else {
      _undoBaseline = null;
    }
  }

  Future<void> _handleInlineUndo() async {
    final baseline = _undoBaseline;
    unawaited(HapticFeedback.selectionClick());
    _clearInlineUndo();
    if (baseline == null) return;
    try {
      await widget.myListViewModel.restoreEntry(baseline);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  Future<void> _quickIncrement(MediaListEntry entry) async {
    final total = entry.media.totalUnits;
    if (_isQuickIncrementing || (total != null && entry.progress >= total)) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    final hadBaseline = _undoBaseline != null;
    _armInlineUndo(entry);
    setState(() => _isQuickIncrementing = true);
    final milestoneWatch = ListMilestoneWatch(
      widget.myListViewModel,
      entry.media.type,
    );
    try {
      final updated = await widget.myListViewModel.incrementProgress(entry);
      if (!mounted) return;
      if (updated.progress == entry.progress &&
          updated.status == entry.status &&
          !hadBaseline) {
        _clearInlineUndo();
      }
      if (milestoneWatch.check() case final milestone?) {
        showAppSnackBar(
          context,
          milestone.message(context.l10n),
          type: AppSnackBarType.success,
          pose: SuriPose.cheering,
        );
      }
    } catch (e) {
      if (!hadBaseline) {
        _clearInlineUndo();
      }
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isQuickIncrementing = false);
    }
  }

  void _openUrl(String url) => unawaited(openExternalLink(context, url));

  Future<void> _toggleFavourite() async {
    if (!widget.authViewModel.session.isAuthenticated) {
      showAppSnackBar(context, context.l10n.signInToFavorite);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    // The answer still counts when the screen was closed before it.
    final profileViewModel = widget.profileViewModel;
    try {
      final isFavourite = await _viewModel.toggleFavourite();
      if (isFavourite == null) return;
      profileViewModel.applyFavourite(_viewModel.media, favourite: isFavourite);
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          context.l10n.errorText(e),
          type: AppSnackBarType.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        widget.myListViewModel,
        widget.authViewModel,
      ]),
      builder: (context, _) {
        final media = _viewModel.media;
        final session = widget.authViewModel.session;
        final baseAccent = session.accentPreset.primary;
        final parsedCover = DynamicColorUtils.parseHex(media.coverColorHex);
        final dynamicAccent =
            session.useDynamicCoverTheme && parsedCover != null
            ? DynamicColorUtils.vibrantOnDark(parsedCover, fallback: baseAccent)
            : baseAccent;

        final myEntry = widget.myListViewModel.findEntry(media.id);
        final followingEntries = _viewModel.followingEntries;
        final trailerUrl = media.trailer?.launchUrl;
        final baseTheme = Theme.of(context);
        final detailTheme = baseTheme.copyWith(
          colorScheme: baseTheme.colorScheme.copyWith(
            primary: dynamicAccent,
            onPrimary: DynamicColorUtils.contrastText(dynamicAccent),
          ),
        );

        return Theme(
          data: detailTheme,
          child: Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            body: RefreshIndicator(
              color: dynamicAccent,
              backgroundColor: AppTheme.surfaceCard,
              onRefresh: () => _viewModel.loadDetails(forceRefresh: true),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  MediaDetailAppBar(
                    media: media,
                    accent: dynamicAccent,
                    isFavourite: _viewModel.isFavourite,
                    onToggleFavourite: _toggleFavourite,
                    onOpenUrl: _openUrl,
                  ),
                  // A lazy list: sections below the fold are only built and
                  // laid out when scrolled near.
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 36),
                    sliver: SliverList.list(
                      children: [
                        MediaDetailHeader(
                          media: media,
                          accent: dynamicAccent,
                          coverHeroTag: widget.coverHeroTag,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: () => _openEditSheet(media, myEntry),
                                style: FilledButton.styleFrom(
                                  backgroundColor: dynamicAccent,
                                  foregroundColor:
                                      DynamicColorUtils.contrastText(
                                        dynamicAccent,
                                      ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                icon: Icon(
                                  myEntry == null
                                      ? AppIcons.add
                                      : AppIcons.edit,
                                  size: 19,
                                ),
                                label: Text(
                                  myEntry == null
                                      ? context.l10n.addToList
                                      : '${myEntry.status.labelFor(context.l10n, media.type)} (${myEntry.progress}${media.totalUnits != null ? '/${media.totalUnits}' : ''})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            if (myEntry != null &&
                                widget
                                    .authViewModel
                                    .session
                                    .isAuthenticated) ...[
                              const SizedBox(width: 10),
                              InlineUndoSwitcher(
                                child: _undoBaseline != null
                                    ? Padding(
                                        key: const ValueKey('detail_undo'),
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: InlineUndoPill(
                                          height: 48,
                                          borderRadius: 14,
                                          compact: trailerUrl != null,
                                          accentColor: dynamicAccent,
                                          onTap: _handleInlineUndo,
                                        ),
                                      )
                                    : const SizedBox.shrink(
                                        key: ValueKey('detail_undo_empty'),
                                      ),
                              ),
                              // Nothing to add once complete or caught up.
                              if (myEntry.canStep ||
                                  (myEntry.status == MediaListStatus.planning &&
                                      media.isReleased))
                                OutlinedButton(
                                  onPressed: _isQuickIncrementing
                                      ? null
                                      : () => _quickIncrement(myEntry),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.scoreAmber,
                                    side: const BorderSide(
                                      color: AppTheme.borderSubtle,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: const Text(
                                    '+1',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                            ],
                            if (trailerUrl != null) ...[
                              const SizedBox(width: 10),
                              IconButton.outlined(
                                onPressed: () => _openUrl(trailerUrl),
                                icon: const Icon(AppIcons.play),
                                tooltip: context.l10n.watchTrailer,
                                style: IconButton.styleFrom(
                                  padding: const EdgeInsets.all(13),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (followingEntries.isNotEmpty)
                          MediaDetailFollowingSection(
                            media: media,
                            entries: followingEntries,
                            accent: dynamicAccent,
                            onOpenUser: _openUserProfile,
                          ),
                        if (media.genres.isNotEmpty) ...[
                          const SizedBox(height: 18),
                          MediaDetailGenreChips(
                            genres: media.genres,
                            accent: dynamicAccent,
                          ),
                        ],
                        if (_viewModel.hasDetails ||
                            media.cleanDescription.isNotEmpty)
                          MediaDetailSynopsis(
                            text: media.synopsis(context.l10n),
                            accent: dynamicAccent,
                          ),
                        if (media.streamingLinks.isNotEmpty)
                          MediaDetailStreamingLinks(
                            media: media,
                            accent: dynamicAccent,
                            onOpenUrl: _openUrl,
                          ),
                        if (_viewModel.isLoading &&
                            media.characters.isEmpty) ...[
                          const SizedBox(height: 24),
                          const Center(child: CircularProgressIndicator()),
                        ] else if (_viewModel.error != null) ...[
                          const SizedBox(height: 16),
                          ErrorEmptyState(
                            pose: SuriPose.forError(_viewModel.error!),
                            title: context.l10n.detailLoadError,
                            message: context.l10n.errorText(_viewModel.error!),
                            actionLabel: context.l10n.tryAgain,
                            onAction: () =>
                                _viewModel.loadDetails(forceRefresh: true),
                          ),
                        ],
                        if (_routeSettled)
                          StaggeredEntrance(
                            index: 0,
                            startedAt: _settledAt,
                            child: MediaDetailRelatedContent(
                              media: media,
                              onOpenMedia: _openOtherMedia,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
