import 'package:anix/domain/models/media.dart';
import 'package:anix/domain/models/media_list_entry.dart';
import 'package:anix/domain/models/user_profile.dart';
import 'package:anix/domain/utils/year_recap.dart';
import 'package:anix/routing/app_routes.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/share_card_parts.dart';
import 'package:anix/ui/core/widgets/solid_block.dart';
import 'package:anix/ui/features/my_list/view_models/my_list_view_model.dart';
import 'package:flutter/material.dart';

/// Opens the pictures of the viewer's year. Only there in December and
/// January, and only when they finished something that year.
class ProfileYearRecapRow extends StatefulWidget {
  const ProfileYearRecapRow({
    super.key,
    required this.profile,
    required this.myListViewModel,
    this.now,
  });

  final UserProfile profile;
  final MyListViewModel myListViewModel;

  /// Today, for tests.
  final DateTime? now;

  @override
  State<ProfileYearRecapRow> createState() => _ProfileYearRecapRowState();
}

class _ProfileYearRecapRowState extends State<ProfileYearRecapRow> {
  bool _isOpening = false;

  Iterable<MediaListEntry> get _entries =>
      MediaType.values.expand(widget.myListViewModel.entriesFor);

  Future<void> _open(int year) async {
    if (_isOpening) return;
    final lists = widget.myListViewModel;
    // The year needs both lists, fresh: a tab loads only its own.
    if (!MediaType.values.every(lists.hasLoadedType)) {
      setState(() => _isOpening = true);
      await lists.loadLists(both: true);
      if (!mounted) return;
      setState(() => _isOpening = false);
      if (!MediaType.values.every(lists.hasLoadedType)) {
        if (lists.error case final error?) {
          showAppSnackBar(
            context,
            context.l10n.errorText(error),
            type: AppSnackBarType.error,
          );
        }
        return;
      }
    }
    final profile = widget.profile;
    final recap = YearRecap.of(
      _entries,
      year: year,
      scoreFormat: profile.scoreFormat,
      favouriteIds: {
        ...profile.favouriteAnimeIds,
        ...profile.favouriteMangaIds,
      },
    );
    if (recap.count == 0) return;
    await AppRoutes.yearCard(context, recap: recap, profile: profile);
  }

  @override
  Widget build(BuildContext context) {
    final year = YearRecap.yearInSeason(widget.now ?? DateTime.now());
    if (year == null || !YearRecap.hasTitles(_entries, year)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SolidBlock(
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: () => _open(year),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Row(
              children: [
                // She sits on the block's bottom edge.
                Image(
                  image: ResizeImage(
                    shareCardAsset('suri_popcorn'),
                    height: 192,
                  ),
                  height: 64,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.yearCardOpen('$year'),
                          style: AppTheme.subSectionTitleStyle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          context.l10n.yearCardOpenHint,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _isOpening
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(
                          AppIcons.chevronRight,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
