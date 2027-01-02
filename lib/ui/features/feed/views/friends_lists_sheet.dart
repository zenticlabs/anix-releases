import 'dart:async';

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/view_models/friends_view_model.dart';
import 'package:anix/ui/features/feed/views/widgets/friend_line.dart';
import 'package:anix/ui/features/feed/views/widgets/friends_lists_line.dart';
import 'package:anix/ui/features/feed/views/widgets/friends_lists_row.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_search_field.dart';
import 'package:flutter/material.dart';

/// Whose list to open: the people the viewer follows, the pinned ones first,
/// and anyone on AniList once they are looked for there.
class FriendsListsSheet extends StatefulWidget {
  const FriendsListsSheet({
    super.key,
    required this.viewModel,
    required this.feedViewModel,
    required this.onOpen,
    required this.onFindPeople,
  });

  final FriendsViewModel viewModel;

  /// Knows the pinned friends and what each one is on.
  final FeedViewModel feedViewModel;
  final ValueChanged<SocialUserSummary> onOpen;
  final VoidCallback onFindPeople;

  @override
  State<FriendsListsSheet> createState() => _FriendsListsSheetState();
}

class _FriendsListsSheetState extends State<FriendsListsSheet> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  bool _isSearching = false;

  /// The search goes past the people followed, until it is closed.
  bool _isOnAniList = false;

  FriendsViewModel get _vm => widget.viewModel;
  FeedViewModel get _feed => widget.feedViewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_vm.load());
    unawaited(_feed.showSavedFriends());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _isSearching = true);
    _focus.requestFocus();
  }

  void _closeSearch() {
    _focus.unfocus();
    _controller.clear();
    setState(() => _isSearching = _isOnAniList = false);
    _vm.onQueryChanged('');
  }

  void _searchAniList() {
    _focus.unfocus();
    setState(() => _isOnAniList = true);
  }

  /// The pinned ones, then everyone by name.
  List<SocialUserSummary> get _people {
    if (_vm.query.isNotEmpty) return _vm.foundFriends;
    final pinned = _feed.pinnedFriends;
    final ids = {for (final friend in pinned) friend.id};
    return [
      ...pinned,
      for (final friend in _vm.items)
        if (!ids.contains(friend.id)) friend,
    ];
  }

  bool _onScroll(ScrollNotification notification) {
    if (_vm.query.isEmpty && notification.metrics.extentAfter < 600) {
      unawaited(_vm.loadMore(auto: true));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isSearching,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _closeSearch();
    },
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: ListenableBuilder(
        listenable: Listenable.merge([_vm, _feed]),
        builder: (context, _) {
          final people = _people;
          final hasNobody =
              people.isEmpty &&
              !_isSearching &&
              !_vm.isLoading &&
              _vm.error == null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              const SheetDragHandle(),
              _top(context),
              Expanded(
                child: hasNobody
                    ? ErrorEmptyState(
                        pose: SuriPose.searchNoResults,
                        title: context.l10n.friendsListsEmptyTitle,
                        message: context.l10n.friendsListsEmptyMessage,
                        actionLabel: context.l10n.searchUsersTitle,
                        onAction: widget.onFindPeople,
                      )
                    : NotificationListener<ScrollNotification>(
                        onNotification: _onScroll,
                        child: _list(context, people),
                      ),
              ),
            ],
          );
        },
      ),
    ),
  );

  /// The sheet's name, whose place the search takes.
  Widget _top(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 6),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.of(
                  context,
                  const Duration(milliseconds: 180),
                ),
                layoutBuilder: (child, others) => Stack(
                  alignment: Alignment.centerLeft,
                  children: [...others, ?child],
                ),
                child: _isSearching
                    ? MyListSearchField(
                        key: const ValueKey('search'),
                        controller: _controller,
                        focusNode: _focus,
                        onChanged: _vm.onQueryChanged,
                        hint: l10n.friendsSearchHint,
                      )
                    : Column(
                        key: const ValueKey('name'),
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.friendsLists,
                            style: const TextStyle(
                              fontSize: 21,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: HorizonColors.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.friendsListsHint,
                            style: const TextStyle(
                              fontSize: 14,
                              color: HorizonColors.textSoft,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              onPressed: _isSearching ? _closeSearch : _openSearch,
              tooltip: _isSearching ? l10n.close : l10n.friendsSearchHint,
              icon: MyListIcon(
                _isSearching ? MyListGlyph.close : MyListGlyph.search,
                color: HorizonColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<SocialUserSummary> people) {
    final others = _isOnAniList && _vm.query.isNotEmpty
        ? _vm.foundOthers
        : const <SocialUserSummary>[];
    final rest = [
      if (others.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
          child: Text(
            context.l10n.friendsOnAniList,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: HorizonColors.textDim,
            ),
          ),
        ),
        for (final user in others) _row(context, user, null),
      ],
      if (_vm.query.isEmpty)
        _end(context, isEmpty: people.isEmpty)
      else
        ..._searchEnd(
          context,
          hasFriends: people.isNotEmpty,
          hasOthers: others.isNotEmpty,
        ),
    ];
    return ListView.builder(
      key: ValueKey(_vm.query.isEmpty),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(
        bottom: 24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      itemCount: people.length + rest.length,
      itemBuilder: (context, index) => index < people.length
          ? _row(context, people[index], _feed.watchingOf(people[index].id))
          : rest[index - people.length],
    );
  }

  /// What they are on, said once for all under the sheet's name.
  Widget _row(BuildContext context, SocialUserSummary user, Media? watching) =>
      FriendsListsRow(
        key: ValueKey(user.id),
        user: user,
        line: watching?.title.userPreferred ?? friendLine(context.l10n, user),
        onTap: () => widget.onOpen(user),
      );

  /// Under the people found: the way to the rest of AniList, or what came of
  /// looking there.
  List<Widget> _searchEnd(
    BuildContext context, {
    required bool hasFriends,
    required bool hasOthers,
  }) {
    final l10n = context.l10n;
    final search = _vm.search;
    if (!_isOnAniList) {
      return [
        if (!hasFriends) _Note(l10n.friendsNoneFound),
        FriendsListsLine(
          leading: const _Lens(),
          title: l10n.friendsSearchAniList(_vm.query),
          titleLines: 2,
          color: HorizonColors.accent,
          onTap: _searchAniList,
        ),
      ];
    }
    return [
      if (search.isLoading || search.isWaiting)
        const _Busy()
      else if (search.error case final error?)
        _Note(l10n.errorText(error), onRetry: search.search)
      else if (!hasOthers)
        _Note(l10n.noUsersFound),
    ];
  }

  /// What comes after the last person followed: more, or an error.
  Widget _end(BuildContext context, {required bool isEmpty}) {
    if (_vm.isLoading) return const _Busy();
    if (_vm.error case final error?) {
      return _Note(
        context.l10n.errorText(error),
        onRetry: isEmpty ? _vm.load : _vm.loadMore,
      );
    }
    if (!_vm.hasNextPage) return const SizedBox.shrink();
    return Center(
      child: TextButton(
        onPressed: _vm.loadMore,
        child: Text(context.l10n.loadMore),
      ),
    );
  }
}

/// In the place of a picture.
class _Lens extends StatelessWidget {
  const _Lens();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: HorizonColors.control,
    ),
    child: SizedBox.square(
      dimension: FriendsListsRow.picture,
      child: Center(
        child: MyListIcon(MyListGlyph.search, color: HorizonColors.accent),
      ),
    ),
  );
}

class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 28),
    child: Center(child: CircularProgressIndicator()),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
    child: Column(
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: HorizonColors.textSoft),
        ),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
      ],
    ),
  );
}
