import 'package:anix/domain/models/media.dart';
import 'package:anix/ui/core/l10n/l10n.dart';
import 'package:anix/ui/core/theme/app_motion.dart';
import 'package:anix/ui/core/theme/horizon_colors.dart';
import 'package:anix/ui/core/widgets/media_cover.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_icons.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_search_field.dart';
import 'package:anix/ui/features/my_list/views/widgets/my_list_type_picker.dart';
import 'package:flutter/material.dart';

/// The search of the list, held by its screen.
typedef MyListSearch = ({
  bool isOpen,
  TextEditingController controller,
  FocusNode focusNode,
  ValueChanged<String> onChanged,
  VoidCallback onOpen,
  VoidCallback onClose,
});

/// The top of the list: whose it is, anime or manga, and search and
/// filters, all in the middle of the same line. Another person's has the way
/// back beside their picture ([onBack]), and the names in the exact middle.
class MyListHeader extends StatelessWidget {
  const MyListHeader({
    super.key,
    required this.type,
    required this.onType,
    required this.avatarUrl,
    required this.avatarLabel,
    required this.onAvatar,
    this.onBack,
    required this.search,
    required this.hasFilters,
    required this.onFilters,
  });

  final MediaType type;
  final ValueChanged<MediaType> onType;
  final String? avatarUrl;

  /// What a tap on the picture opens, for who cannot see it.
  final String avatarLabel;
  final VoidCallback onAvatar;

  /// Set on a page of its own.
  final VoidCallback? onBack;
  final MyListSearch search;
  final bool hasFilters;
  final VoidCallback onFilters;

  /// The middle of the picture and the buttons, from the top.
  static const double _middle = 33.5;
  static const double _round = 40;
  static const double _margin = 20;

  /// Where a capsule's two halves are wider than their picture, for the
  /// finger.
  static const double _touch = 44;

  static const double _capsule = 80;

  @override
  Widget build(BuildContext context) {
    final names = MyListTypePickerBar.heightOf(context);
    return SizedBox(
      height: _middle + names / 2 + 7,
      child: AnimatedSwitcher(
        duration: AppMotion.of(context, const Duration(milliseconds: 180)),
        child: search.isOpen
            ? _searching(context)
            : Stack(
                key: const ValueKey('top'),
                children: [_names(names), _whose(context), _actions(context)],
              ),
      ),
    );
  }

  Widget _names(double height) {
    final isCentered = onBack != null;
    const side = _margin + _capsule + 4;
    return Positioned(
      left: isCentered ? side : _margin + _round + 12,
      right: isCentered ? side : side + 4,
      top: _middle - height / 2,
      height: height,
      child: MyListTypePickerBar(
        type: type,
        onType: onType,
        isCentered: isCentered,
      ),
    );
  }

  Widget _whose(BuildContext context) {
    final onBack = this.onBack;
    final picture = Semantics(
      button: true,
      label: avatarLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAvatar,
        child: SizedBox(
          width: onBack == null ? _touch : _round,
          height: _touch,
          child: Align(
            alignment: Alignment.centerLeft,
            child: MediaCover.avatar(imageUrl: avatarUrl, size: _round),
          ),
        ),
      ),
    );
    const reach = 8.0;
    return Positioned(
      left: onBack == null ? _margin : _margin - reach,
      top: _middle - _touch / 2,
      height: _touch,
      child: onBack == null
          ? picture
          : Stack(
              children: [
                _capsuleBehind(left: reach),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      button: true,
                      label: context.l10n.back,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onBack,
                        child: const SizedBox(
                          width: reach + _capsule - _round,
                          height: _touch,
                          child: Padding(
                            padding: EdgeInsets.only(left: reach + 9),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: MyListIcon(
                                MyListGlyph.back,
                                color: HorizonColors.text,
                                line: 1.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    picture,
                  ],
                ),
              ],
            ),
    );
  }

  /// The capsule behind two round halves, lower than where a finger counts.
  Widget _capsuleBehind({double left = 0, double right = 0}) => Positioned(
    left: left,
    right: right,
    top: (_touch - _round) / 2,
    height: _round,
    child: const DecoratedBox(
      decoration: ShapeDecoration(
        color: HorizonColors.control,
        shape: StadiumBorder(),
      ),
    ),
  );

  Widget _actions(BuildContext context) {
    const spare = _touch - _capsule / 2;
    final search = _button(
      context,
      glyph: MyListGlyph.search,
      label: type == MediaType.anime
          ? context.l10n.searchAnimeHint
          : context.l10n.searchMangaHint,
      onTap: this.search.onOpen,
      padding: const EdgeInsets.only(left: spare),
    );
    final filters = _filters(context, const EdgeInsets.only(right: spare));
    return Positioned(
      right: _margin - spare,
      top: _middle - _touch / 2,
      child: Stack(
        children: [
          _capsuleBehind(left: spare, right: spare),
          Row(mainAxisSize: MainAxisSize.min, children: [search, filters]),
        ],
      ),
    );
  }

  Widget _filters(BuildContext context, EdgeInsets padding) => _button(
    context,
    glyph: MyListGlyph.filter,
    label: context.l10n.sortAndFilter,
    onTap: onFilters,
    color: hasFilters ? HorizonColors.accent : HorizonColors.text,
    padding: padding,
  );

  Widget _button(
    BuildContext context, {
    required MyListGlyph glyph,
    required String label,
    required VoidCallback onTap,
    Color color = HorizonColors.text,
    EdgeInsets padding = EdgeInsets.zero,
  }) => Semantics(
    button: true,
    label: label,
    child: Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.square(
          dimension: _touch,
          child: Padding(
            padding: padding,
            child: Center(child: MyListIcon(glyph, color: color)),
          ),
        ),
      ),
    ),
  );

  Widget _searching(BuildContext context) => Padding(
    key: const ValueKey('search'),
    padding: const EdgeInsets.fromLTRB(_margin, 8, _margin - 10, 0),
    child: Row(
      children: [
        Expanded(
          child: MyListSearchField(
            controller: search.controller,
            focusNode: search.focusNode,
            onChanged: search.onChanged,
            hint: type == MediaType.anime
                ? context.l10n.searchAnimeHint
                : context.l10n.searchMangaHint,
          ),
        ),
        const SizedBox(width: 6),
        _filters(context, EdgeInsets.zero),
        _button(
          context,
          glyph: MyListGlyph.close,
          label: context.l10n.close,
          onTap: search.onClose,
        ),
      ],
    ),
  );
}
