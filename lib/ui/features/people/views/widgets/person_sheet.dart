import 'dart:async';

import 'package:anix/domain/models/person_detail.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_icons.dart';
import 'package:anix/ui/core/theme/app_theme.dart';
import 'package:anix/ui/core/widgets/app_feedback.dart';
import 'package:anix/ui/core/widgets/favourite_button.dart';
import 'package:anix/ui/core/widgets/inline_error_banner.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/core/widgets/sheet_drag_handle.dart';
import 'package:anix/ui/core/widgets/skeleton_loader.dart';
import 'package:anix/ui/features/people/view_models/person_detail_view_model.dart';
import 'package:anix/ui/features/people/views/widgets/person_about.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The space between a person's sheet and its content.
const double personSheetInset = 16;

/// The sheet of a character or of someone who makes titles: picture, name,
/// heart and text, then the [sections] of its kind.
class PersonSheet<T extends PersonDetail> extends StatefulWidget {
  const PersonSheet({
    super.key,
    required this.viewModel,
    required this.name,
    required this.imageUrl,
    required this.siteUrl,
    required this.sections,
    required this.onOpenLink,
    required this.onOpenSite,
    this.caption,
    this.isSharedFavourite = false,
  });

  /// Owned by the route, not disposed here.
  final PersonDetailViewModel<T> viewModel;

  /// What to show until the details arrive.
  final String name;
  final String? imageUrl;
  final String siteUrl;

  /// A line under the name, once the details are there.
  final String? Function(T detail)? caption;
  final List<Widget> Function(BuildContext context, T detail) sections;

  /// A link in the text was tapped.
  final ValueChanged<String> onOpenLink;
  final ValueChanged<String> onOpenSite;

  /// Whether the person whose profile this opened from likes them too.
  final bool isSharedFavourite;

  @override
  State<PersonSheet<T>> createState() => _PersonSheetState<T>();
}

class _PersonSheetState<T extends PersonDetail> extends State<PersonSheet<T>> {
  PersonDetailViewModel<T> get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    unawaited(_vm.load());
  }

  Future<void> _toggleFavourite() async {
    if (!_vm.isSignedIn) {
      showAppSnackBar(context, context.l10n.signInToFavorite);
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    try {
      await _vm.toggleFavourite();
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        context.l10n.errorText(e),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) => _buildSheet(context, _vm.detail),
  );

  Widget _buildSheet(BuildContext context, T? detail) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.78,
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetDragHandle(),
              const SizedBox(height: 14),
              _inset(_header(context, detail)),
              const SizedBox(height: 16),
              if (_vm.isLoading)
                const _PersonSkeleton()
              else if (_vm.error case final error?) ...[
                _inset(InlineErrorBanner(error: error, onRetry: _vm.load)),
                const SizedBox(height: 16),
              ] else if (detail != null) ...[
                if (detail.about.isNotEmpty) ...[
                  _inset(
                    Text(
                      context.l10n.about,
                      style: AppTheme.subSectionTitleStyle,
                    ),
                  ),
                  _inset(
                    PersonAbout(
                      blocks: detail.about,
                      onOpenUrl: widget.onOpenLink,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                ...widget.sections(context, detail),
              ],
              _inset(
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenSite(detail?.siteUrl ?? widget.siteUrl);
                    },
                    icon: const Icon(AppIcons.openExternal, size: 17),
                    label: Text(context.l10n.openOnAniList),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _inset(Widget child) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: personSheetInset),
    child: child,
  );

  Widget _header(BuildContext context, T? detail) {
    final nativeName = detail?.nativeName ?? '';
    final caption = detail == null ? null : widget.caption?.call(detail);
    const smallStyle = TextStyle(fontSize: 12.5, color: AppTheme.textSecondary);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MediaCover(
          imageUrl: detail?.imageUrl ?? widget.imageUrl,
          width: 84,
          height: 118,
          hero: false,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail?.name ?? widget.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (nativeName.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(nativeName, style: smallStyle),
              ],
              if (caption != null && caption.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(caption, style: smallStyle),
              ],
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (widget.isSharedFavourite)
                    _Pill(
                      icon: AppIcons.heart,
                      label: context.l10n.favoriteInCommon,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                  if (detail != null && detail.favourites > 0)
                    _Pill(
                      icon: AppIcons.star,
                      label: context.l10n.favoritesCount(detail.favourites),
                      color: AppTheme.scoreAmber,
                    ),
                ],
              ),
            ],
          ),
        ),
        FavouriteButton(
          isFavourite: detail?.isFavourite,
          onPressed: _toggleFavourite,
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder for the "about" text and works row while the details load.
class _PersonSkeleton extends StatelessWidget {
  const _PersonSkeleton();

  @override
  Widget build(BuildContext context) {
    return SkeletonScope(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          personSheetInset,
          0,
          personSheetInset,
          16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SkeletonBox(width: 80, height: 14),
            const SizedBox(height: 10),
            for (var i = 0; i < 4; i++) ...[
              SkeletonBox(
                width: i == 3 ? 180 : double.infinity,
                height: 11,
                borderRadius: 6,
              ),
              const SizedBox(height: 7),
            ],
            const SizedBox(height: 12),
            SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, _) =>
                    const SkeletonBox(width: 96, height: 128, borderRadius: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
