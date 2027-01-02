import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_state.dart';
import 'package:flutter/material.dart';

/// The list could not be loaded and none is saved on the phone.
class MyListFailed extends StatelessWidget {
  const MyListFailed({
    super.key,
    required this.error,
    required this.onRetry,
    this.isMine = true,
  });

  final Object error;
  final VoidCallback onRetry;

  /// The viewer's own list.
  final bool isMine;

  static bool isOffline(Object error) =>
      error is AniListException && error.code == AniListErrorCode.offline;

  /// AniList itself is the one that fails.
  static bool isDown(Object error) =>
      error is AniListException &&
      switch (error.code) {
        AniListErrorCode.timeout ||
        AniListErrorCode.unreachable ||
        AniListErrorCode.unexpectedResponse ||
        AniListErrorCode.http ||
        AniListErrorCode.emptyData => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOffline = MyListFailed.isOffline(error);
    return MyListState(
      pose: isOffline ? SuriPose.offline : SuriPose.tryAgain,
      title: isMine ? l10n.stateLoadError : l10n.listLoadError,
      message: isOffline
          ? l10n.stateOffline
          : isDown(error)
          ? isMine
                ? l10n.stateAniListDownMine
                : l10n.stateAniListDown
          : l10n.errorText(error),
      actions: [
        (
          label: l10n.tryAgain,
          icon: AppIcons.refresh,
          onTap: onRetry,
          isMain: true,
        ),
      ],
    );
  }
}
