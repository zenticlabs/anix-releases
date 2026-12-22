import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/auth/view_models/auth_view_model.dart';
import 'package:anix/ui/features/duo/view_models/duo_view_model.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_exclusive_section.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_header_card.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_shared_section.dart';
import 'package:anix/ui/features/duo/views/widgets/duo_stats_section.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_hero_header.dart';
import 'package:anix/ui/features/profile/views/widgets/profile_sticky_tab_bar_delegate.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DuoView extends StatefulWidget {
  const DuoView({
    super.key,
    required this.viewModel,
    required this.authViewModel,
    required this.myListViewModel,
  });

  /// Owned by the route (`AppRoutes.duo`), not disposed here.
  final DuoViewModel viewModel;
  final AuthViewModel authViewModel;
  final MyListViewModel myListViewModel;

  @override
  State<DuoView> createState() => _DuoViewState();
}

class _DuoViewState extends State<DuoView> {
  late final DuoViewModel _viewModel;
  int _subTab = 0; // 0: shared, 1: exclusive, 2: stats
  final _sharedSearchController = TextEditingController();
  final _exclusiveSearchController = TextEditingController();
  final Set<int> _addingPlanMediaIds = <int>{};

  /// When the current tab's cards appeared, for their staggered entrance:
  /// reset when the tab changes and when a comparison (another friend or
  /// media type) arrives.
  DateTime _shownAt = DateTime.now();
  String? _shownKey;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _headerKey = GlobalKey();

  /// True once the tabs stick to the top: their bar turns opaque.
  final ValueNotifier<bool> _tabBarPinned = ValueNotifier(false);

  double get _collapseOffset =>
      _headerKey.currentContext?.size?.height ?? 600.0;

  void _updateTabBarPinned() {
    if (!_scrollController.hasClients) return;
    _tabBarPinned.value = _scrollController.offset >= _collapseOffset - 0.5;
  }

  void _selectSubTab(int tab) {
    if (tab == _subTab) return;
    setState(() {
      _subTab = tab;
      _shownAt = DateTime.now();
    });
    // From deep in one list, open the other at its top, tabs still pinned.
    final collapseOffset = _collapseOffset;
    if (_scrollController.hasClients &&
        _scrollController.offset > collapseOffset) {
      _scrollController.jumpTo(collapseOffset);
    }
  }

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel..loadComparison();
    _scrollController.addListener(_updateTabBarPinned);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateTabBarPinned);
    _scrollController.dispose();
    _tabBarPinned.dispose();
    _sharedSearchController.dispose();
    _exclusiveSearchController.dispose();
    super.dispose();
  }

  void _openDetails(Media media) {
    AppRoutes.mediaDetail(context, media);
  }

  void _openUserProfile(String username) {
    AppRoutes.userProfile(context, username);
  }

  Future<void> _showChangeFriendSheet() async {
    await AppRoutes.userSearch(
      context,
      onSelectProfile: _openUserProfile,
      onSelectCompare: (username) {
        _sharedSearchController.clear();
        _exclusiveSearchController.clear();
        if (mounted && _subTab != 0) {
          setState(() => _subTab = 0);
        }
        _viewModel.setTargetUsername(username);
      },
    );
  }

  Future<void> _quickAddPlanning(Media media) async {
    if (_addingPlanMediaIds.contains(media.id)) return;
    setState(() => _addingPlanMediaIds.add(media.id));
    try {
      await widget.myListViewModel.saveEntry(
        mediaId: media.id,
        status: MediaListStatus.planning,
        progress: 0,
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.savedToYourList(media.title.userPreferred),
        type: AppSnackBarType.success,
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.addToListFailed(context.l10n.errorText(e)),
        type: AppSnackBarType.error,
      );
    } finally {
      if (mounted) {
        setState(() => _addingPlanMediaIds.remove(media.id));
      }
    }
  }

  PreferredSizeWidget _appBar(DuoViewModel vm) => AppBar(
    backgroundColor: AppTheme.amoledBlack,
    title: Text(
      '@${vm.targetUsername}',
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _viewModel,
        widget.myListViewModel,
        widget.authViewModel,
      ]),
      builder: (context, _) {
        final vm = _viewModel;
        final comp = vm.currentComparison;
        final shownKey = comp == null
            ? null
            : '${vm.targetUsername}/${vm.selectedType.name}';
        if (shownKey != null && shownKey != _shownKey) {
          _shownAt = DateTime.now();
        }
        _shownKey = shownKey;

        if (vm.isLoading && vm.error == null && comp == null) {
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            appBar: _appBar(vm),
            body: const MyListSkeleton(itemCount: 5),
          );
        }
        if (vm.error != null && comp == null) {
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            appBar: _appBar(vm),
            body: ErrorEmptyState(
              pose: SuriPose.forError(vm.error!),
              title: context.l10n.duoLoadError,
              message: context.l10n.errorText(vm.error!),
              actionLabel: context.l10n.tryAgain,
              onAction: () => vm.loadComparison(force: true),
            ),
          );
        }
        if (comp == null) {
          return Scaffold(
            backgroundColor: AppTheme.amoledBlack,
            appBar: _appBar(vm),
          );
        }

        final subTabs = [
          context.l10n.duoTabShared(comp.shared.length),
          context.l10n.duoTabExclusive(comp.onlyFriend.length),
          context.l10n.stats,
        ];

        return Scaffold(
          backgroundColor: AppTheme.amoledBlack,
          body: RefreshIndicator(
            onRefresh: () => vm.loadComparison(force: true),
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: ProfileHeroHeader(
                    key: _headerKey,
                    bannerUrl: comp.friend.bannerUrl,
                    fallbackCoverUrl: null,
                    avatarUrl: comp.friend.avatarUrl,
                    leading: const BackButton(),
                    actions: [
                      IconButton(
                        onPressed: () => AppRoutes.duoCard(context, comp),
                        icon: const Icon(AppIcons.share),
                        tooltip: context.l10n.duoShare,
                      ),
                      IconButton(
                        onPressed: _showChangeFriendSheet,
                        icon: const Icon(AppIcons.switchAccount),
                        tooltip: context.l10n.switchUser,
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (vm.error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: InlineErrorBanner(
                                error: vm.error!,
                                showsSaved: true,
                                onRetry: () => vm.loadComparison(force: true),
                              ),
                            ),
                          DuoHeaderCard(
                            comparison: comp,
                            type: vm.selectedType,
                            typeSelector: _PillRow(
                              labels: [context.l10n.anime, context.l10n.manga],
                              selectedIndex: MediaType.values.indexOf(
                                vm.selectedType,
                              ),
                              minHeight: 38,
                              onSelect: (i) =>
                                  vm.setSelectedType(MediaType.values[i]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: ProfileStickyTabBarDelegate(
                    tabs: subTabs,
                    selectedIndex: _subTab,
                    onSelect: _selectSubTab,
                    solidBackground: _tabBarPinned,
                    topInset: MediaQuery.paddingOf(context).top,
                    extent:
                        56 *
                        MediaQuery.textScalerOf(
                          context,
                        ).scale(1.0).clamp(1.0, 1.5),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 10)),
                if (_subTab == 0)
                  DuoSharedSection(
                    shownAt: _shownAt,
                    viewModel: vm,
                    comparison: comp,
                    searchController: _sharedSearchController,
                    onOpenMedia: _openDetails,
                  )
                else if (_subTab == 2)
                  DuoStatsSection(
                    comparison: comp,
                    type: vm.selectedType,
                    onOpenMedia: _openDetails,
                  )
                else
                  DuoExclusiveSection(
                    shownAt: _shownAt,
                    viewModel: vm,
                    comparison: comp,
                    searchController: _exclusiveSearchController,
                    myListViewModel: widget.myListViewModel,
                    addingPlanMediaIds: _addingPlanMediaIds,
                    onOpenMedia: _openDetails,
                    onQuickAdd: _quickAddPlanning,
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Centered [PillTab]s that shrink to fit one line.
class _PillRow extends StatelessWidget {
  const _PillRow({
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
    this.minHeight = 44,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            PillTab(
              label: labels[i],
              active: i == selectedIndex,
              minHeight: minHeight,
              onTap: () {
                if (i == selectedIndex) return;
                HapticFeedback.selectionClick();
                onSelect(i);
              },
            ),
          ],
        ],
      ),
    );
  }
}
