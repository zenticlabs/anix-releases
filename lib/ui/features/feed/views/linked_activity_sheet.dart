import 'package:anix/domain/models/anilist_exception.dart';
import 'package:anix/domain/models/feed_models.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/widgets/error_empty_state.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/suri_illustration.dart';
import 'package:flutter/material.dart';

/// An activity known only by its address: loads it, then shows [builder].
class LinkedActivitySheet extends StatefulWidget {
  const LinkedActivitySheet({
    super.key,
    required this.load,
    required this.builder,
  });

  /// Null when AniList has it no more.
  final Future<FeedActivityItem?> Function() load;
  final Widget Function(FeedActivityItem item) builder;

  @override
  State<LinkedActivitySheet> createState() => _LinkedActivitySheetState();
}

class _LinkedActivitySheetState extends State<LinkedActivitySheet> {
  late Future<FeedActivityItem?> _activity = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _activity,
    builder: (context, snapshot) {
      if (snapshot.data case final item?) return widget.builder(item);
      final isLoading = snapshot.connectionState != ConnectionState.done;
      final error =
          snapshot.error ??
          const AniListException(AniListErrorCode.activityNotFound);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetDragHandle(),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 72),
                child: CircularProgressIndicator(),
              )
            else
              ErrorEmptyState(
                pose: SuriPose.forError(error),
                title: context.l10n.activityLoadError,
                message: context.l10n.errorText(error),
                actionLabel: context.l10n.tryAgain,
                onAction: () => setState(() => _activity = widget.load()),
              ),
          ],
        ),
      );
    },
  );
}
