import 'dart:async';

import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/pill_tab.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/features/feed/view_models/feed_friends.dart';
import 'package:anix/ui/features/feed/view_models/feed_view_model.dart';
import 'package:anix/ui/features/feed/view_models/friends_view_model.dart';
import 'package:anix/ui/features/feed/views/widgets/friend_line.dart';
import 'package:anix/ui/features/feed/views/widgets/person_row.dart';
import 'package:anix/ui/features/feed/views/widgets/person_row_button.dart';
import 'package:flutter/material.dart';

/// Everyone the viewer follows, and new people to follow. Profiles open over
/// it, so that the way back leads to the same place of the list.
class FriendsSheet extends StatefulWidget {
  const FriendsSheet({
    super.key,
    required this.viewModel,
    required this.feedViewModel,
    required this.onOpenUser,
    this.startsAtDiscover = false,
  });

  final FriendsViewModel viewModel;

  /// Holds the pinned friends and who posted last.
  final FeedViewModel feedViewModel;
  final ValueChanged<String> onOpenUser;
  final bool startsAtDiscover;

  @override
  State<FriendsSheet> createState() => _FriendsSheetState();
}

class _FriendsSheetState extends State<FriendsSheet> {
  final _controller = TextEditingController();
  late bool _discover = widget.startsAtDiscover;

  /// The friends pinned when the viewer began to pick others, who stay on top
  /// so that nothing moves under the finger; null when not picking.
  List<SocialUserSummary>? _pinnedBefore;
  bool get _isPicking => _pinnedBefore != null;

  FriendsViewModel get _vm => widget.viewModel;
  FeedViewModel get _feed => widget.feedViewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_vm.load());
    if (_discover) unawaited(_vm.loadSuggestions());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _show({required bool discover}) {
    setState(() => _discover = discover);
    unawaited(discover ? _vm.loadSuggestions() : _vm.refreshIfStale());
  }

  void _startPicking() => setState(() => _pinnedBefore = _feed.pinnedFriends);

  void _stopPicking() {
    _controller.clear();
    setState(() {
      _pinnedBefore = null;
      _vm.onQueryChanged('');
    });
  }

  Future<void> _toggleFollow(SocialUserSummary user) async {
    try {
      await _vm.toggleFollow(user);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (!_discover &&
        _vm.query.isEmpty &&
        notification.metrics.axis == Axis.vertical &&
        notification.metrics.extentAfter < 600) {
      unawaited(_vm.loadMore(auto: true));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isPicking,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _stopPicking();
    },
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.88,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListenableBuilder(
          listenable: Listenable.merge([_vm, _feed]),
          builder: (context, _) {
            final l10n = context.l10n;
            final isSearching = _vm.query.isNotEmpty;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                const SheetDragHandle(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.search,
                    onChanged: (raw) => setState(() => _vm.onQueryChanged(raw)),
                    decoration: InputDecoration(
                      hintText: l10n.friendsSearchHint,
                      prefixIcon: const Icon(AppIcons.search, size: 20),
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).deleteButtonTooltip,
                              icon: const Icon(AppIcons.close, size: 18),
                              onPressed: () {
                                _controller.clear();
                                setState(() => _vm.onQueryChanged(''));
                              },
                            ),
                    ),
                  ),
                ),
                if (_isPicking)
                  _PickingBar(onDone: _stopPicking)
                else if (!isSearching)
                  _tabs(context),
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: CustomScrollView(
                      key: ValueKey((isSearching, _discover, _isPicking)),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        if (isSearching)
                          ..._found(context)
                        else if (_discover)
                          ..._suggested(context)
                        else
                          ..._friends(context),
                        const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _tabs(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 12, right: 12),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Row(
                spacing: 8,
                children: [
                  PillTab(
                    label: l10n.friendsCount(_feed.friendsTotal),
                    active: !_discover,
                    onTap: () => _show(discover: false),
                  ),
                  PillTab(
                    label: l10n.discoverPeople,
                    active: _discover,
                    onTap: () => _show(discover: true),
                  ),
                ],
              ),
            ),
          ),
          if (!_discover && _vm.items.isNotEmpty)
            IconButton(
              tooltip: l10n.pinFriends,
              onPressed: _startPicking,
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.surfaceElevated,
                foregroundColor: AppTheme.textSecondary,
                minimumSize: const Size.square(44),
              ),
              icon: const Icon(AppIcons.pin, size: 20),
            ),
        ],
      ),
    );
  }

  List<Widget> _friends(BuildContext context) {
    final l10n = context.l10n;
    final pinned = _pinnedBefore ?? _feed.pinnedFriends;
    final pinnedIds = {for (final friend in pinned) friend.id};
    // Few friends need no second way to the same faces.
    final recent = _isPicking || _feed.friendsTotal <= FeedFriends.shortcutCount
        ? const <SocialUserSummary>[]
        : _feed.recentPosters
              .where((friend) => !pinnedIds.contains(friend.id))
              .take(5)
              .toList();
    final hasSections = pinned.isNotEmpty || recent.isNotEmpty;
    return [
      if (pinned.isNotEmpty)
        ..._section(l10n.friendsPinned, pinned, marksPinned: false),
      if (recent.isNotEmpty) ..._section(l10n.friendsPostedRecently, recent),
      if (_vm.items.isNotEmpty)
        ..._section(hasSections ? l10n.friendsAllByName : null, _vm.items),
      if (_vm.isLoading)
        const _Busy()
      else if (_vm.error != null)
        _Message(l10n.errorText(_vm.error!), onRetry: _retryFriends)
      else if (_vm.hasNextPage)
        SliverToBoxAdapter(
          child: Center(
            child: TextButton(
              onPressed: _vm.loadMore,
              child: Text(l10n.loadMore),
            ),
          ),
        )
      else if (_vm.items.isEmpty)
        _Message(l10n.noUsersFound),
    ];
  }

  void _retryFriends() =>
      unawaited(_vm.items.isEmpty ? _vm.load() : _vm.loadMore());

  List<Widget> _section(
    String? title,
    List<SocialUserSummary> friends, {
    bool marksPinned = true,
  }) => [
    if (title != null) _Title(title) else const _Gap(),
    SliverList.builder(
      itemCount: friends.length,
      itemBuilder: (context, index) =>
          _friendRow(context, friends[index], marksPinned: marksPinned),
    ),
  ];

  Widget _friendRow(
    BuildContext context,
    SocialUserSummary friend, {
    required bool marksPinned,
  }) {
    final isPinned = _feed.isPinned(friend.id);
    return PersonRow(
      user: friend,
      line: friendLine(
        context.l10n,
        friend,
        watching: _feed.watchingOf(friend.id),
      ),
      isPicked: _isPicking ? isPinned : null,
      isPinned: marksPinned && isPinned && !_isPicking,
      onTap: () =>
          _isPicking ? _feed.togglePin(friend) : widget.onOpenUser(friend.name),
    );
  }

  List<Widget> _suggested(BuildContext context) {
    final l10n = context.l10n;
    final suggestions = _vm.suggestions;
    if (_vm.suggestionsError != null) {
      return [
        _Message(
          l10n.errorText(_vm.suggestionsError!),
          onRetry: _vm.loadSuggestions,
        ),
      ];
    }
    if (suggestions == null) return const [_Busy()];
    if (suggestions.isEmpty) return [_Message(l10n.peopleLikeYouEmpty)];
    return [
      _Title(l10n.peopleLikeYou, hint: l10n.peopleLikeYouHint),
      SliverList.builder(
        itemCount: suggestions.length,
        itemBuilder: (context, index) {
          final person = suggestions[index];
          final titles = [
            for (final media in person.shared.take(2))
              media.title.userPreferred,
          ].join(', ');
          return _strangerRow(person.user, l10n.titlesInCommon(titles));
        },
      ),
    ];
  }

  Widget _strangerRow(SocialUserSummary user, String? line) => PersonRow(
    user: user,
    line: line,
    onTap: () => widget.onOpenUser(user.name),
    trailing: PersonRowButton.follow(
      context,
      isFollowing: _vm.isFollowing(user),
      onPressed: () => _toggleFollow(user),
    ),
  );

  List<Widget> _found(BuildContext context) {
    final l10n = context.l10n;
    final friends = _vm.foundFriends;
    // Only friends can be pinned.
    final others = _isPicking ? const <SocialUserSummary>[] : _vm.foundOthers;
    final search = _vm.search;
    return [
      if (friends.isNotEmpty) ..._section(l10n.friendsYours, friends),
      if (others.isNotEmpty) ...[
        _Title(l10n.friendsOnAniList),
        SliverList.builder(
          itemCount: others.length,
          itemBuilder: (context, index) =>
              _strangerRow(others[index], friendLine(l10n, others[index])),
        ),
      ],
      if (search.isLoading || search.isWaiting)
        const _Busy()
      else if (search.error != null)
        _Message(l10n.errorText(search.error!), onRetry: search.search)
      else if (friends.isEmpty && others.isEmpty)
        _Message(l10n.noUsersFound),
    ];
  }
}

class _PickingBar extends StatelessWidget {
  const _PickingBar({required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            context.l10n.pinFriendsTitle,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        PersonRowButton(label: context.l10n.done, onPressed: onDone),
      ],
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text, {this.hint});

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          if (hint != null)
            Text(
              hint!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.textSecondary,
              ),
            ),
        ],
      ),
    ),
  );
}

class _Gap extends StatelessWidget {
  const _Gap();

  @override
  Widget build(BuildContext context) =>
      const SliverToBoxAdapter(child: SizedBox(height: 10));
}

class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) => const SliverToBoxAdapter(
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: Center(child: CircularProgressIndicator()),
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text(context.l10n.tryAgain)),
        ],
      ),
    ),
  );
}
